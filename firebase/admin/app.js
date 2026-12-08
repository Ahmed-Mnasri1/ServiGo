// Site admin ServiGo. Aucune donnée n'est insérée en HTML : tout passe par textContent.
import { initializeApp } from 'https://www.gstatic.com/firebasejs/11.0.2/firebase-app.js';
import { getAuth, signInWithEmailAndPassword, signOut, onAuthStateChanged } from 'https://www.gstatic.com/firebasejs/11.0.2/firebase-auth.js';
import {
  getFirestore, collection, query, where, limit, getDocs, getDoc, getCountFromServer, documentId, doc, updateDoc, addDoc, deleteDoc, serverTimestamp, Timestamp,
} from 'https://www.gstatic.com/firebasejs/11.0.2/firebase-firestore.js';

// Clé publique d'application web : ce n'est pas un secret, la sécurité vient des règles Firestore.
const app = initializeApp({
  apiKey: 'AIzaSyAtgx4nf98RESfVIogRFs6F8dd52UIUjZQ',
  authDomain: 'servigo-tn.firebaseapp.com',
  projectId: 'servigo-tn',
  appId: '1:626775592727:web:3d8567a8aced755ba27152',
});
const auth = getAuth(app);
const db = getFirestore(app);
const $ = (id) => document.getElementById(id);

// shortcut: on charge au plus 500 documents par liste et on filtre dans le navigateur
// (Firestore n'a pas de recherche texte). Au-delà, passer à Algolia/Typesense.
const MAX = 500;

function el(tag, props = {}, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (k === 'class') e.className = v;
    else if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
    else e[k] = v;
  }
  for (const k of kids) e.append(k);
  return e;
}

// ---- Connexion : le compte doit être dans la liste admin des règles Firestore.
$('login').addEventListener('submit', async (ev) => {
  ev.preventDefault();
  $('err').textContent = '';
  try {
    await signInWithEmailAndPassword(auth, $('email').value, $('pass').value);
  } catch {
    $('err').textContent = 'Identifiants incorrects.';
  }
});
$('out').addEventListener('click', () => signOut(auth));

onAuthStateChanged(auth, async (user) => {
  // Est admin celui que les règles laissent lire le journal (liste fermée côté serveur).
  const isAdmin = user ? await getDocs(query(collection(db, 'audit'), limit(1))).then(() => true, () => false) : false;
  $('login').hidden = Boolean(isAdmin);
  $('app').hidden = !isAdmin;
  $('out').hidden = !user;
  $('who').textContent = user?.email ?? '';
  if (user && !isAdmin) {
    $('err').textContent = 'Ce compte n’a pas le droit admin.';
    await signOut(auth);
  }
  if (isAdmin) show('users');
});

// ---- Données
const fetchAll = async (name) => {
  const snap = await getDocs(query(collection(db, name), limit(MAX)));
  return snap.docs.map((d) => ({ id: d.id, ...d.data() }));
};
const where2 = async (name, field, value) => {
  const snap = await getDocs(query(collection(db, name), where(field, '==', value), limit(MAX)));
  return snap.docs.map((d) => ({ id: d.id, ...d.data() }));
};
const count = async (name, ...w) => (await getCountFromServer(query(collection(db, name), ...w))).data().count;
const log = (action, target, details) =>
  addDoc(collection(db, 'audit'), { adminId: auth.currentUser.uid, action, target, details: details ?? '', at: serverTimestamp() });

const date = (t) => (t instanceof Timestamp ? t.toDate().toLocaleString('fr-FR') : t ? String(t) : '');
const ms = (t) => (t instanceof Timestamp ? t.toMillis() : 0);
const newest = (list, f = 'createdAt') => list.sort((a, b) => ms(b[f]) - ms(a[f]));
const has = (text, q) => String(text ?? '').toLowerCase().includes(q);

// Noms lisibles : on garde la table des comptes en mémoire pour traduire les identifiants.
let people = new Map(); // uid -> { phone, client: nom, provider: nom }
async function loadPeople() {
  const [users, provs, claims] = await Promise.all([fetchAll('clients'), fetchAll('providers'), fetchAll('phones')]);
  people = new Map();
  for (const u of users) people.set(u.id, { phone: u.phone, client: [u.firstName, u.lastName].filter(Boolean).join(' ') });
  for (const p of provs) people.set(p.id, { ...people.get(p.id), phone: people.get(p.id)?.phone ?? p.phone, provider: p.name });
  return { users, provs, claims };
}
// Un numéro a un compte client et/ou un compte prestataire : deux comptes séparés, chacun son nom.
const who = (uid, role = 'client') => {
  const p = people.get(uid);
  return p ? `${p[role] || (role === 'provider' ? 'Prestataire' : 'Client')} · ${p.phone ?? '?'}` : uid;
};

// Libère un numéro (mot de passe oublié) : supprime ses réservations, ses comptes et ses photos.
// L'utilisateur Firebase Authentication reste à supprimer à la main dans la console.
// shortcut: les favoris et l'historique (contacts, avis) restent ; les règles ne laissent pas l'admin supprimer les favoris.
async function releasePhone(phone) {
  if (!confirm(`Libérer le +216 ${phone} ?
Le compte client, le compte prestataire (profil, photos, CIN, diplôme) et la réservation du numéro seront supprimés. Action définitive.`)) return;
  for (const role of ['client', 'provider']) {
    const claim = doc(db, 'phones', `${role}_${phone}`);
    const uid = (await getDoc(claim)).data()?.uid;
    if (!uid) continue;
    if (role === 'provider') {
      for (const sub of ['photos', 'private']) {
        for (const d of (await getDocs(collection(db, `providers/${uid}/${sub}`))).docs) await deleteDoc(d.ref);
      }
      await deleteDoc(doc(db, 'providers', uid));
    } else {
      await deleteDoc(doc(db, 'clients', uid));
    }
    await deleteDoc(claim);
  }
  await log('release', phone, 'numéro libéré');
  alert(`Numéro libéré. Supprimez aussi l'utilisateur ${phone}@phone.servigo.app dans Firebase → Authentication.`);
  refresh();
}
const releaseButton = (phone) => el('button', { class: 'danger', onclick: () => releasePhone(phone) }, 'Libérer ce numéro');

// Note moyenne des prestataires, recalculée depuis les avis visibles.
// shortcut: remplace la fonction Cloud (functions/index.js, forfait Blaze) ; à lancer à la main.
async function recomputeRatings() {
  const [revs, provs] = await Promise.all([fetchAll('reviews'), fetchAll('providers')]);
  const sums = new Map();
  for (const r of revs.filter((v) => v.hidden === false)) {
    const s = sums.get(r.providerId) ?? { n: 0, total: 0 };
    s.n++; s.total += r.stars;
    sums.set(r.providerId, s);
  }
  let changed = 0;
  for (const p of provs) {
    const s = sums.get(p.id);
    const avg = s ? Math.round((s.total / s.n) * 10) / 10 : 0;
    const n = s ? s.n : 0;
    if (p.ratingAvg === avg && p.ratingCount === n) continue;
    await updateDoc(doc(db, 'providers', p.id), { ratingAvg: avg, ratingCount: n });
    changed++;
  }
  await log('recompute_ratings', `${provs.length} prestataires`, `${changed} modifiés`);
  alert(`${changed} note(s) mise(s) à jour sur ${provs.length} prestataires.`);
  refresh();
}

// Approuve en une fois les profils de test (champ seed: true) : jamais un vrai profil.
async function approveSeeded() {
  const list = (await where2('providers', 'seed', true)).filter((p) => p.verification === 'pending');
  if (!list.length || !confirm(`Approuver ${list.length} profils de test ?`)) return;
  for (const p of list) await updateDoc(doc(db, 'providers', p.id), { verification: 'verified', verifiedAt: serverTimestamp(), rejectReason: '', updatedAt: serverTimestamp() });
  await log('approve_seed', `${list.length} profils`, 'profils de test');
  refresh();
}
const toolbar = (...buttons) => $('view').prepend(el('div', { class: 'row' }, ...buttons));

// Les images s'ouvrent petites ; un clic les agrandit, un second clic les réduit.
const enlargeable = (img) => { img.onclick = () => img.classList.toggle('big'); return img; };

// Galerie : les photos publiques de tous les prestataires (jamais la CIN ni le diplôme).
// Chaque carte ne lit ses photos que quand elle apparaît à l'écran.
async function gallery() {
  const { provs } = await loadPeople();
  const rows = newest(provs.filter((p) => p.saved), 'updatedAt');
  const loaded = new Set();
  const observer = new IntersectionObserver((entries) => {
    for (const e of entries) {
      if (!e.isIntersecting) continue;
      observer.unobserve(e.target);
      const { id, zone } = e.target._p;
      if (loaded.has(id)) continue;
      loaded.add(id);
      getDocs(collection(db, `providers/${id}/photos`)).then((snap) => {
        const photos = snap.docs.map((d) => ({ id: d.id, ...d.data() })).sort((a, b) => a.id.localeCompare(b.id, 'fr', { numeric: true }));
        zone.replaceChildren(...(photos.length ? photos.map((d) => enlargeable(el('img', { alt: d.id, title: d.id === 'profile' ? 'Photo de profil' : `Photo de travail ${Number(d.id.slice(1)) + 1}`, src: `data:${d.mime};base64,${d.data}` }))) : [el('span', { class: 'muted' }, 'Aucune photo')]));
      }).catch((err) => { zone.textContent = `Erreur : ${err.code ?? err.message}`; loaded.delete(id); });
    }
  }, { rootMargin: '200px' });
  const grid = el('div', { class: 'gallery' });
  const info = el('p', { class: 'muted' });
  const search = el('input', { type: 'search', placeholder: 'Rechercher un prestataire (nom, métier, ville)…', oninput: () => draw() });
  function draw() {
    const q = search.value.trim().toLowerCase();
    const shown = rows.filter((p) => !q || [p.name, p.categoryId, p.city, p.governorate, p.phone].some((t) => has(t, q)));
    info.textContent = `${shown.length} sur ${rows.length} prestataires`;
    grid.replaceChildren(...shown.map((p) => {
      const zone = el('div', { class: 'thumbs' }, el('span', { class: 'muted' }, 'Chargement…'));
      const card = el('div', { class: 'card' }, el('strong', {}, p.name), el('div', { class: 'muted' }, `${p.categoryId ?? '?'} · ${p.city ?? ''} ${p.governorate ?? ''}`), zone);
      card._p = { id: p.id, zone };
      observer.observe(card);
      return card;
    }));
  }
  $('view').replaceChildren(el('h2', {}, 'Photos des prestataires'), el('div', { class: 'row' }, el('div', { class: 'grow' }, search)), info, grid);
  draw();
}

// ---- Onglets
const tabs = {
  users: ['Clients', users],
  providers: ['Prestataires', () => providersTab('verified')],
  pending: ['À vérifier', () => providersTab('pending')],
  rejected: ['Prestataires refusés', () => providersTab('rejected')],
  suspended: ['Prestataires suspendus', () => providersTab('suspended')],
  photos: ['Photos', gallery],
  contacts: ['Contacts', contacts],
  reviews: ['Avis', reviews],
  reports: ['Signalements', reports],
  audit: ['Journal', audit],
};
let current = 'users';
function show(name) {
  current = name;
  $('tabs').replaceChildren(...Object.entries(tabs).map(([k, [label]]) =>
    el('button', { class: k === name ? 'active' : '', onclick: () => show(k) }, label)));
  $('view').replaceChildren(el('p', { class: 'muted' }, 'Chargement…'));
  tabs[name][1]().catch((e) => $('view').replaceChildren(el('p', {}, `Erreur : ${e.code ?? e.message}`)));
}
const refresh = () => show(current);

// ---- Outils d'affichage
function fmt(v) {
  if (v === null || v === undefined || v === '') return '—';
  if (v instanceof Timestamp) return date(v);
  if (Array.isArray(v)) return v.length ? v.map(fmt).join(' ; ') : '—';
  if (typeof v === 'object') return Object.entries(v).filter(([, x]) => x !== null && x !== '').map(([k, x]) => `${k}: ${fmt(x)}`).join(', ') || '—';
  if (typeof v === 'boolean') return v ? 'oui' : 'non';
  return String(v);
}
// Tous les champs d'un document, sans rien cacher.
const allFields = (obj) => el('table', { class: 'kv' },
  ...Object.keys(obj).sort().map((k) => el('tr', {}, el('th', {}, k), el('td', {}, fmt(obj[k])))));

function select(label, options, onchange) {
  const s = el('select', { onchange: () => onchange(s.value) }, el('option', { value: '' }, label), ...options.map((o) => el('option', { value: o }, o)));
  return s;
}

// Liste avec recherche + filtres + détail dépliable.
function listView({ title, rows, columns, searchIn, filters = [], detail, empty = 'Rien à afficher.' }) {
  const state = { q: '', f: {} };
  const out = el('div', {});
  const search = el('input', { type: 'search', placeholder: 'Rechercher (nom, numéro, ville, texte…)', oninput: () => { state.q = search.value.trim().toLowerCase(); draw(); } });
  const bar = el('div', { class: 'row' }, el('div', { class: 'grow' }, search));
  for (const f of filters) {
    const opts = f.options ?? [...new Set(rows.map((r) => f.get(r)).filter(Boolean))].sort();
    bar.append(select(f.label, opts, (v) => { state.f[f.label] = v; draw(); }));
  }
  const info = el('p', { class: 'muted' });
  const list = el('div', {});
  function draw() {
    const shown = rows.filter((r) =>
      (!state.q || searchIn(r).some((t) => has(t, state.q))) &&
      filters.every((f) => !state.f[f.label] || String(f.get(r)) === state.f[f.label]));
    info.textContent = `${shown.length} sur ${rows.length}${rows.length >= MAX ? ` (affichage limité à ${MAX})` : ''}`;
    list.replaceChildren(...(shown.length ? shown.map(item) : [el('p', { class: 'muted' }, empty)]));
  }
  function item(r) {
    const head = el('summary', {}, ...columns.map((c) => el('span', { class: 'col' }, c(r))));
    return el('details', { class: 'card' }, head, detail ? el('div', { class: 'detail' }, detail(r)) : '');
  }
  out.append(el('h2', {}, title), bar, info, list);
  draw();
  $('view').replaceChildren(out);
}

const tag = (t) => el('span', { class: 'tag' }, t);
const bold = (t) => el('strong', {}, t || '(sans nom)');

// ---- Accueil : les chiffres
async function home() {
  const [u, c, p, pend, ct, rv, rp] = await Promise.all([
    count('phones', where(documentId(), '>=', 'client_'), where(documentId(), '<', 'client`')),
    count('phones', where(documentId(), '>=', 'provider_'), where(documentId(), '<', 'provider`')),
    count('providers', where('saved', '==', true)), count('providers', where('verification', '==', 'pending'), where('saved', '==', true)),
    count('contacts'), count('reviews'), count('reports', where('status', '==', 'open')),
  ]);
  const box = (label, n, tab) => el('button', { class: 'stat', onclick: () => show(tab) }, el('div', { class: 'num' }, String(n)), label);
  $('view').replaceChildren(el('h2', {}, 'Vue d’ensemble'), el('div', { class: 'stats' },
    box('Clients', u, 'users'), box('Comptes prestataires', c, 'users'), box('Profils prestataires publiés', p, 'providers'),
    box('À vérifier', pend, 'pending'), box('Contacts', ct, 'contacts'), box('Avis', rv, 'reviews'), box('Signalements ouverts', rp, 'reports')));
}

// ---- Utilisateurs (clients et prestataires)
async function users() {
  const { users: list, provs, claims } = await loadPeople();
  const byUid = new Map(list.map((u) => [u.id, u]));
  const provById = new Map(provs.map((p) => [p.id, p]));
  // Tables séparées : clients (une ligne par compte client) et providers.
  const rows = claims.map((c) => {
    const [role, phone] = c.id.split('_');
    return { id: c.id, uid: c.uid, role, phone, createdAt: c.createdAt };
  });
  const nameOf = (r) => (r.role === 'provider' ? provById.get(r.uid)?.name : people.get(r.uid)?.client);
  listView({
    title: 'Clients',
    rows: newest(rows.filter((r) => r.role === 'client')),
    searchIn: (r) => [r.phone, r.uid, r.role, nameOf(r)],
    columns: [
      (r) => bold(nameOf(r) || `+216 ${r.phone}`),
      (r) => tag(r.role === 'provider' ? 'Prestataire' : 'Client'),
      (r) => el('span', { class: 'muted' }, `${r.phone} · inscrit le ${date(r.createdAt)}`),
    ],
    detail: (r) => {
      if (r.role === 'provider') {
        const p = provById.get(r.uid);
        return p ? el('div', {}, el('p', { class: 'muted' }, 'Détails et validation : onglet Prestataires.'), allFields(p)) : el('p', { class: 'muted' }, 'Profil pas encore enregistré.');
      }
      const u = byUid.get(r.uid) ?? r;
      const box = el('div', {}, releaseButton(r.phone), allFields(u), el('p', { class: 'muted' }, 'Chargement de l’activité…'));
      userActivity({ id: r.uid, phone: r.phone }, box);
      return box;
    },
  });
}
async function userActivity(r, box) {
  const [cts, revs, reps, favs, prov] = await Promise.all([
    where2('contacts', 'clientId', r.id), where2('reviews', 'authorId', r.id), where2('reports', 'reporterId', r.id),
    getDocs(collection(db, `clients/${r.id}/favorites`)).then((s) => s.docs.map((d) => d.id)),
    where2('providers', 'phone', r.phone).then((l) => l.filter((x) => x.id === r.id)),
  ]);
  box.lastChild.replaceWith(el('div', {},
    el('h4', {}, `Contacts passés (${cts.length})`), ...cts.map((c) => el('div', {}, `${date(c.at)} · ${c.kind} → ${who(c.providerId, 'provider')}`)),
    el('h4', {}, `Avis écrits (${revs.length})`), ...revs.map((v) => el('div', {}, `${'★'.repeat(v.stars)} sur ${who(v.providerId, 'provider')} : ${v.text}`)),
    el('h4', {}, `Signalements faits (${reps.length})`), ...reps.map((v) => el('div', {}, `${v.reason} sur ${who(v.providerId, 'provider')}`)),
    el('h4', {}, `Favoris (${favs.length})`), ...favs.map((id) => el('div', {}, who(id))),
    prov.length ? el('p', { class: 'muted' }, 'Ce compte a aussi un profil prestataire (onglet Prestataires).') : ''));
}

// ---- Prestataires : tous, ou seulement ceux à vérifier
// mode : 'verified' (vérifiés, actifs), 'pending' (à vérifier), 'rejected' ou 'suspended'.
async function providersTab(mode) {
  const { provs } = await loadPeople();
  const [allContacts, allReviews, allReports] = await Promise.all([fetchAll('contacts'), fetchAll('reviews'), fetchAll('reports')]);
  const keep = {
    verified: (p) => p.saved && p.verification === 'verified' && !p.suspended,
    pending: (p) => p.saved && p.verification === 'pending' && !p.suspended,
    rejected: (p) => p.saved && p.verification === 'rejected' && !p.suspended,
    suspended: (p) => p.suspended,
  }[mode];
  const rows = newest(provs.filter(keep), 'updatedAt');
  listView({
    title: { verified: 'Prestataires vérifiés', pending: 'Prestataires à vérifier', rejected: 'Prestataires refusés', suspended: 'Prestataires suspendus' }[mode],
    rows,
    searchIn: (r) => [r.name, r.phone, r.city, r.governorate, r.categoryId, r.description, r.id, ...(r.services ?? [])],
    filters: [
      { label: 'Tous les métiers', get: (r) => r.categoryId },
      { label: 'Tous les gouvernorats', get: (r) => r.governorate },
    ],
    columns: [
      (r) => bold(r.name),
      (r) => tag(`${r.categoryId ?? '?'} · ${r.governorate ?? '?'}`),
      (r) => tag(r.suspended ? 'suspendu' : r.verification),
      (r) => el('span', { class: 'muted' }, `${r.phone ?? '?'} · maj ${date(r.updatedAt)}`),
    ],
    detail: (r) => providerDetail(r, allContacts, allReviews, allReports),
    empty: 'Aucun prestataire dans cette liste.',
  });
  if (mode === 'pending') toolbar(el('button', { onclick: approveSeeded }, 'Approuver les profils de test'));
}
function providerDetail(p, allContacts, allReviews, allReports) {
  const reason = el('input', { placeholder: 'Motif du refus (obligatoire pour refuser)', maxLength: 300 });
  const act = async (fn) => { await fn(); refresh(); };
  const upd = (data) => updateDoc(doc(db, 'providers', p.id), { ...data, updatedAt: serverTimestamp() });
  const cts = allContacts.filter((c) => c.providerId === p.id);
  const revs = allReviews.filter((v) => v.providerId === p.id);
  const reps = allReports.filter((v) => v.providerId === p.id);
  return el('div', {},
    el('p', {}, el('strong', {}, 'Statut : '), p.suspended ? 'suspendu' : p.verification ?? '?', p.rejectReason ? ` (${p.rejectReason})` : ''),
    el('div', { class: 'row' },
      el('button', { class: 'primary', disabled: p.verification === 'verified', onclick: () => act(async () => { await upd({ verification: 'verified', verifiedAt: serverTimestamp(), rejectReason: '' }); await log('approve', p.id, p.name); }) }, p.verification === 'verified' ? 'Approuvé ✓' : 'Approuver'),
      el('button', { class: 'danger', onclick: () => {
        if (reason.value.trim().length < 3) { reason.focus(); return; }
        return act(async () => { await upd({ verification: 'rejected', rejectReason: reason.value.trim() }); await log('reject', p.id, reason.value.trim()); });
      } }, 'Refuser'),
      el('button', { onclick: () => act(async () => { await upd({ suspended: !p.suspended }); await log(p.suspended ? 'unsuspend' : 'suspend', p.id, p.name); }) }, p.suspended ? 'Réactiver' : 'Suspendre')),
    el('p', {}, reason),
    p.phone ? el('p', {}, releaseButton(p.phone)) : '',
    documentViewer(p),
    photosViewer(p),
    allFields(p),
    el('h4', {}, `Contacts reçus (${cts.length})`), ...cts.map((c) => el('div', {}, `${date(c.at)} · ${c.kind} · ${who(c.clientId)}`)),
    el('h4', {}, `Avis reçus (${revs.length})`), ...revs.map((v) => el('div', {}, `${'★'.repeat(v.stars)} ${v.text} — ${who(v.authorId)}${v.hidden ? ' [masqué]' : ''}`)),
    el('h4', {}, `Signalements (${reps.length})`), ...reps.map((v) => el('div', {}, `${v.status} · ${v.reason} — ${v.details} (${who(v.reporterId)})`)));
}

// CIN et diplôme : lus seulement au premier clic (une ouverture = une ligne de journal).
// Chaque document a sa zone : un autre clic la masque ou la réaffiche, sans relire ni dupliquer.
// Photo de profil et photos de travaux (publiques une fois le prestataire vérifié : pas de ligne de journal).
function photosViewer(p) {
  const zone = el('div', { class: 'docs' });
  const btn = el('button', {}, 'Afficher les photos');
  let loaded = false;
  btn.onclick = async () => {
    if (loaded) { zone.hidden = !zone.hidden; btn.textContent = `${zone.hidden ? 'Afficher' : 'Masquer'} les photos`; return; }
    btn.disabled = true;
    try {
      const snap = await getDocs(collection(db, `providers/${p.id}/photos`));
      const photos = snap.docs.map((d) => ({ id: d.id, ...d.data() })).sort((a, b) => a.id.localeCompare(b.id, 'fr', { numeric: true }));
      if (!photos.length) zone.append(el('p', { class: 'muted' }, 'Aucune photo envoyée.'));
      for (const d of photos) zone.append(el('h4', {}, d.id === 'profile' ? 'Photo de profil' : `Photo de travail ${Number(d.id.slice(1)) + 1}`), enlargeable(el('img', { alt: d.id, src: `data:${d.mime};base64,${d.data}` })));
      loaded = true;
      btn.textContent = 'Masquer les photos';
    } catch (e) {
      zone.append(el('p', { class: 'muted' }, `Erreur : ${e.message}`));
    } finally {
      btn.disabled = false;
    }
  };
  return el('div', {}, btn, zone);
}

function documentViewer(p) {
  const slot = (kind, label, title) => {
    const zone = el('div', { class: 'docs' });
    let state = 'idle'; // idle -> loading -> loaded
    const btn = el('button', {}, `Afficher ${label}`);
    btn.onclick = async () => {
      if (state === 'loading') return;
      if (state === 'loaded') {
        zone.hidden = !zone.hidden;
        btn.textContent = `${zone.hidden ? 'Afficher' : 'Masquer'} ${label}`;
        return;
      }
      state = 'loading';
      btn.disabled = true;
      try {
        const snap = await getDoc(doc(db, `providers/${p.id}/private/${kind}`));
        await log(`view_${kind}`, p.id, p.name);
        if (!snap.exists()) {
          zone.append(el('p', { class: 'muted' }, `${title} : non envoyé(e).`));
        } else {
          const d = snap.data();
          zone.append(
            el('h4', {}, `${title} (envoyé(e) le ${date(d.updatedAt)})`),
            enlargeable(el('img', { alt: title, src: `data:${d.mime};base64,${d.data}` })));
        }
        state = 'loaded';
        btn.textContent = `Masquer ${label}`;
      } catch (e) {
        state = 'idle'; // on peut réessayer
        zone.append(el('p', { class: 'muted' }, `Erreur : ${e.message}`));
      } finally {
        btn.disabled = false;
      }
    };
    return { btn, zone };
  };
  const cin = slot('cin', 'la CIN', 'CIN');
  const diploma = slot('diploma', 'le diplôme', 'Diplôme');
  return el('div', {},
    el('div', { class: 'row' }, cin.btn, diploma.btn,
      el('span', { class: 'muted' }, 'Chaque ouverture est inscrite dans le journal.')),
    cin.zone, diploma.zone);
}

// ---- Contacts, avis, signalements
async function contacts() {
  await loadPeople();
  listView({
    title: 'Contacts (appels et WhatsApp)',
    rows: newest(await fetchAll('contacts'), 'at'),
    searchIn: (r) => [who(r.clientId), who(r.providerId, 'provider'), r.kind],
    filters: [{ label: 'Tous les types', options: ['call', 'whatsapp'], get: (r) => r.kind }],
    columns: [(r) => bold(who(r.clientId)), (r) => el('span', {}, '→ ' + who(r.providerId, 'provider')), (r) => tag(r.kind), (r) => el('span', { class: 'muted' }, date(r.at))],
    detail: (r) => allFields(r),
  });
}
async function reviews() {
  await loadPeople();
  listView({
    title: 'Avis',
    rows: newest(await fetchAll('reviews')),
    searchIn: (r) => [r.text, who(r.authorId), who(r.providerId, 'provider'), ...(r.tags ?? [])],
    filters: [{ label: 'Toutes les notes', options: ['1', '2', '3', '4', '5'], get: (r) => r.stars }, { label: 'Visibles et masqués', options: ['visible', 'masqué'], get: (r) => (r.hidden ? 'masqué' : 'visible') }],
    columns: [(r) => bold('★'.repeat(r.stars)), (r) => el('span', {}, r.text), (r) => el('span', { class: 'muted' }, `${who(r.authorId)} → ${who(r.providerId, 'provider')}`), (r) => tag(r.hidden ? 'masqué' : 'visible')],
    detail: (r) => el('div', {}, el('button', { onclick: async () => { await updateDoc(doc(db, 'reviews', r.id), { hidden: !r.hidden }); await log(r.hidden ? 'show_review' : 'hide_review', r.id); refresh(); } }, r.hidden ? 'Réafficher' : 'Masquer cet avis'), allFields(r)),
  });
  toolbar(el('button', { onclick: recomputeRatings }, 'Recalculer les notes'));
}
async function reports() {
  await loadPeople();
  listView({
    title: 'Signalements',
    rows: newest(await fetchAll('reports')),
    searchIn: (r) => [r.reason, r.details, who(r.providerId, 'provider'), who(r.reporterId)],
    filters: [{ label: 'Ouverts et clos', options: ['open', 'closed'], get: (r) => r.status }],
    columns: [(r) => bold(r.reason), (r) => el('span', { class: 'muted' }, `sur ${who(r.providerId, 'provider')} par ${who(r.reporterId)}`), (r) => tag(r.status), (r) => el('span', { class: 'muted' }, date(r.createdAt ?? r.at))],
    detail: (r) => el('div', {}, el('button', { onclick: async () => { await updateDoc(doc(db, 'reports', r.id), { status: r.status === 'open' ? 'closed' : 'open' }); await log('toggle_report', r.id); refresh(); } }, r.status === 'open' ? 'Clôturer' : 'Rouvrir'), allFields(r)),
  });
}
async function audit() {
  listView({
    title: 'Journal des actions admin',
    rows: newest(await fetchAll('audit'), 'at'),
    searchIn: (r) => [r.action, r.details, r.target],
    filters: [{ label: 'Toutes les actions', get: (r) => r.action }],
    columns: [(r) => bold(r.action), (r) => el('span', {}, r.details ?? ''), (r) => el('span', { class: 'muted' }, date(r.at))],
    detail: (r) => allFields(r),
  });
}
