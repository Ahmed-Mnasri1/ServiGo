// Fonctions Cloud : seules à écrire la note d'un prestataire (les règles
// interdisent au prestataire de la modifier lui-même).
const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

initializeApp();

exports.updateRating = onDocumentWritten('reviews/{id}', async (event) => {
  const after = event.data?.after?.data();
  const before = event.data?.before?.data();
  const providerId = (after ?? before)?.providerId;
  if (!providerId) return;
  const db = getFirestore();
  const snap = await db.collection('reviews')
    .where('providerId', '==', providerId).where('hidden', '==', false).get();
  const n = snap.size;
  const avg = n ? snap.docs.reduce((s, d) => s + d.data().stars, 0) / n : 0;
  // shortcut: relit tous les avis à chaque changement ; passer à un compteur incrémental au-delà de quelques centaines d'avis.
  await db.doc(`providers/${providerId}`).set(
    { ratingAvg: Math.round(avg * 10) / 10, ratingCount: n },
    { merge: true },
  );
});
