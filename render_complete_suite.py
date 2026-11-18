import os
import time
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.options import Options

def render_html(html, out_path, width=2400, height=992):
    opts = Options()
    opts.add_argument('--headless')
    opts.add_argument(f'--window-size={width},{height}')
    opts.add_argument('--force-device-scale-factor=1')
    opts.add_argument('--hide-scrollbars')
    opts.add_argument('--no-sandbox')
    opts.add_argument('--disable-gpu')
    
    driver = webdriver.Chrome(options=opts)
    temp_path = os.path.abspath(f"temp_{os.path.basename(out_path)}.html")
    with open(temp_path, "w", encoding="utf-8") as f:
        f.write(html)
    driver.get("file:///" + temp_path.replace("\\", "/"))
    time.sleep(1.2) # Allow fonts & layout to settle
    driver.save_screenshot(out_path)
    driver.quit()
    if os.path.exists(temp_path):
        os.remove(temp_path)
    print(f"Generated: {out_path} ({os.path.getsize(out_path)} bytes)")

# =============================================================================
# 1. HAPPY PATH (SLIDE 5)
# =============================================================================
def generate_happy_path():
    html = """<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 2400px;
    height: 992px;
    background: #f8fafc;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    display: flex;
    flex-direction: column;
    padding: 24px 60px;
    overflow: hidden;
  }
  .stage-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    border-bottom: 1px solid #e2e8f0;
    padding-bottom: 12px;
  }
  .stage-title {
    font-size: 26px;
    font-weight: 800;
    color: #0f172a;
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .stage-badge {
    background: #02569b;
    color: #fff;
    font-size: 13px;
    font-weight: 700;
    padding: 4px 12px;
    border-radius: 6px;
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }
  .stage-sub {
    font-size: 16px;
    color: #64748b;
    font-weight: 500;
  }
  .phones-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex: 1;
    position: relative;
  }
  .phone-col {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 12px;
  }
  .step-pill {
    background: #ffffff;
    border: 1.5px solid #cbd5e1;
    padding: 6px 18px;
    border-radius: 20px;
    font-size: 14px;
    font-weight: 700;
    color: #02569b;
    box-shadow: 0 2px 6px rgba(0,0,0,0.05);
    display: flex;
    align-items: center;
    gap: 6px;
  }
  .step-pill.active {
    background: #02569b;
    color: #ffffff;
    border-color: #02569b;
  }
  .phone-chassis {
    width: 480px;
    height: 820px;
    background: #0f172a;
    border-radius: 48px;
    padding: 10px;
    box-shadow: 0 20px 45px -10px rgba(15, 23, 42, 0.25), 0 0 0 2px #334155;
    display: flex;
    flex-direction: column;
    position: relative;
  }
  .phone-inner {
    width: 100%;
    height: 100%;
    background: #ffffff;
    border-radius: 40px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    position: relative;
  }
  .status-bar {
    height: 42px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 28px;
    font-size: 13px;
    font-weight: 700;
    color: #0f172a;
    z-index: 10;
  }
  .status-bar.dark {
    color: #ffffff;
  }
  .island {
    width: 110px;
    height: 24px;
    background: #000000;
    border-radius: 20px;
    position: absolute;
    top: 9px;
    left: 50%;
    transform: translateX(-50%);
    z-index: 20;
  }
  .home-bar {
    width: 130px;
    height: 4.5px;
    background: #0f172a;
    border-radius: 4px;
    margin: 8px auto 6px;
  }
  .home-bar.dark { background: #ffffff; }

  .flow-arrow {
    width: 44px;
    height: 44px;
    background: #ffffff;
    border: 2px solid #93c5fd;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #2563eb;
    font-size: 20px;
    font-weight: 800;
    box-shadow: 0 4px 10px rgba(37, 99, 235, 0.15);
  }

  /* SCREEN 1 */
  .screen-header-1 {
    padding: 10px 20px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .logo-text { font-size: 22px; font-weight: 800; color: #02569b; }
  .loc-badge { background: #eff6ff; color: #1e40af; padding: 4px 10px; border-radius: 12px; font-size: 12px; font-weight: 600; }
  .search-input-box {
    margin: 8px 18px;
    background: #f1f5f9;
    border: 1.5px solid #cbd5e1;
    border-radius: 14px;
    padding: 12px 16px;
    display: flex;
    align-items: center;
    gap: 10px;
    font-size: 14px;
    color: #1e293b;
    font-weight: 500;
  }
  .filter-row {
    display: flex;
    gap: 8px;
    padding: 0 18px 10px;
  }
  .chip {
    padding: 6px 12px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 700;
    border: 1px solid #cbd5e1;
    background: #ffffff;
    color: #475569;
  }
  .chip.active { background: #02569b; color: #ffffff; border-color: #02569b; }
  .chip.green { background: #dcfce7; color: #15803d; border-color: #86efac; }
  
  .artisan-card {
    margin: 8px 18px;
    background: #ffffff;
    border: 1.5px solid #e2e8f0;
    border-radius: 18px;
    padding: 14px;
    box-shadow: 0 4px 12px rgba(0,0,0,0.04);
  }
  .artisan-card.highlight {
    border-color: #3b82f6;
    box-shadow: 0 6px 16px rgba(59, 130, 246, 0.12);
  }
  .card-top { display: flex; gap: 14px; align-items: center; }
  .avatar-circ {
    width: 52px;
    height: 52px;
    border-radius: 50%;
    background: #dbeafe;
    color: #1d4ed8;
    font-weight: 800;
    font-size: 18px;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 2px solid #3b82f6;
    flex-shrink: 0;
  }
  .card-info { flex: 1; }
  .card-name { font-size: 16px; font-weight: 800; color: #0f172a; }
  .card-job { font-size: 13px; color: #64748b; margin-top: 1px; font-weight: 500; }
  .card-rating { font-size: 13px; color: #d97706; font-weight: 700; margin-top: 3px; }
  .status-tag-green {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    background: #f0fdf4;
    color: #16a34a;
    border: 1px solid #bbf7d0;
    padding: 4px 10px;
    border-radius: 8px;
    font-size: 11.5px;
    font-weight: 700;
    margin-top: 8px;
  }

  /* SCREEN 2 */
  .profile-banner {
    background: linear-gradient(135deg, #02569b, #1d4ed8);
    height: 110px;
    position: relative;
    padding: 12px 18px;
    color: #ffffff;
    display: flex;
    justify-content: space-between;
  }
  .back-btn { font-size: 20px; font-weight: bold; cursor: pointer; }
  .profile-avatar-wrap {
    margin-top: -45px;
    display: flex;
    flex-direction: column;
    align-items: center;
  }
  .profile-avatar {
    width: 82px;
    height: 82px;
    border-radius: 50%;
    background: #ffffff;
    border: 3.5px solid #ffffff;
    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 28px;
    font-weight: 800;
    color: #02569b;
  }
  .p-name { font-size: 20px; font-weight: 800; color: #0f172a; margin-top: 6px; }
  .p-trade { font-size: 14px; color: #64748b; font-weight: 600; }
  .trust-pill {
    background: #eff6ff;
    border: 1px solid #bfdbfe;
    color: #1e40af;
    font-size: 12px;
    font-weight: 700;
    padding: 5px 14px;
    border-radius: 12px;
    margin-top: 8px;
  }
  .review-box {
    margin: 14px 18px;
    background: #f8fafc;
    border: 1.5px solid #e2e8f0;
    border-radius: 16px;
    padding: 14px;
  }
  .review-head { display: flex; justify-content: space-between; align-items: center; }
  .review-quote {
    font-size: 12.5px;
    color: #334155;
    font-style: italic;
    line-height: 1.45;
    margin-top: 8px;
  }
  .btn-call {
    margin: 10px 18px 6px;
    background: #02569b;
    color: #ffffff;
    border-radius: 14px;
    padding: 14px;
    text-align: center;
    font-size: 15px;
    font-weight: 700;
    box-shadow: 0 4px 12px rgba(2, 86, 155, 0.25);
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
  }
  .btn-wa {
    margin: 0 18px 8px;
    background: #16a34a;
    color: #ffffff;
    border-radius: 14px;
    padding: 14px;
    text-align: center;
    font-size: 15px;
    font-weight: 700;
    box-shadow: 0 4px 12px rgba(22, 163, 74, 0.25);
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
  }

  /* SCREEN 3 */
  .call-screen {
    background: #0b1120;
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: space-between;
    padding: 20px 24px 30px;
    color: #ffffff;
  }
  .call-top { text-align: center; margin-top: 20px; }
  .call-avatar {
    width: 96px;
    height: 96px;
    border-radius: 50%;
    background: #1e293b;
    border: 3px solid #3b82f6;
    margin: 0 auto 16px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 34px;
    font-weight: 800;
    color: #60a5fa;
  }
  .call-name { font-size: 23px; font-weight: 800; }
  .call-phone { font-size: 15px; color: #94a3b8; margin-top: 4px; }
  .call-status { font-size: 14px; color: #38bdf8; margin-top: 8px; font-weight: 600; }
  .call-badge {
    background: #161e31;
    border: 1px solid #27334e;
    padding: 8px 16px;
    border-radius: 12px;
    font-size: 12px;
    color: #94a3b8;
    text-align: center;
    margin: 16px 0;
  }
  .end-btn {
    width: 68px;
    height: 68px;
    border-radius: 50%;
    background: #dc2626;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 26px;
    font-weight: bold;
    color: #ffffff;
    box-shadow: 0 6px 20px rgba(220, 38, 38, 0.4);
  }

  /* SCREEN 4 */
  .rating-screen {
    background: #1e293b;
    flex: 1;
    display: flex;
    flex-direction: column;
    justify-content: flex-end;
  }
  .rating-modal {
    background: #ffffff;
    border-radius: 32px 32px 0 0;
    padding: 22px 20px;
    display: flex;
    flex-direction: column;
    align-items: center;
  }
  .grab-handle { width: 44px; height: 5px; background: #cbd5e1; border-radius: 3px; margin-bottom: 14px; }
  .star-row { font-size: 36px; color: #f59e0b; margin: 10px 0; letter-spacing: 4px; }
  .tags-row { display: flex; gap: 8px; margin: 10px 0; }
  .review-text-input {
    width: 100%;
    background: #f8fafc;
    border: 1.5px solid #cbd5e1;
    border-radius: 14px;
    padding: 12px;
    font-size: 12.5px;
    color: #1e293b;
    line-height: 1.4;
    margin: 10px 0 14px;
  }
  .btn-submit {
    width: 100%;
    background: #16a34a;
    color: #ffffff;
    border-radius: 14px;
    padding: 14px;
    text-align: center;
    font-size: 15px;
    font-weight: 700;
  }
</style>
</head>
<body>

<div class="stage-header">
  <div class="stage-title">
    <span class="stage-badge">Parcours Client</span>
    Walkthrough Prototype Étape par Étape (Le Happy Path)
  </div>
  <div class="stage-sub">Flux continu sans barrière d'inscription : recherche, contact 1-tap & notation vérifiée</div>
</div>

<div class="phones-row">
  <!-- PHONE 1 -->
  <div class="phone-col">
    <div class="step-pill active">Étape 01 · Recherche Locale</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner">
        <div class="status-bar">
          <span>09:41</span>
          <span>5G 100%</span>
        </div>
        <div class="screen-header-1">
          <div class="logo-text">ServiGo</div>
          <div class="loc-badge">📍 Grand Tunis</div>
        </div>
        <div class="search-input-box">
          <span>🔍</span>
          <span>Plombier, Fuite d'eau...</span>
        </div>
        <div class="filter-row">
          <span class="chip active">Plomberie</span>
          <span class="chip green">● Dispo de suite</span>
          <span class="chip">★ 4.5+</span>
        </div>
        <div class="artisan-card highlight">
          <div class="card-top">
            <div class="avatar-circ">HM</div>
            <div class="card-info">
              <div class="card-name">Hédi Mejri</div>
              <div class="card-job">Plombier Sanitaire · Ben Arous</div>
              <div class="card-rating">★ 4.9 (42 avis) · 1.2 km</div>
            </div>
          </div>
          <div class="status-tag-green">● DISPONIBLE IMMÉDIATEMENT</div>
        </div>
        <div class="artisan-card">
          <div class="card-top">
            <div class="avatar-circ" style="background:#fef3c7; color:#b45309; border-color:#f59e0b;">KB</div>
            <div class="card-info">
              <div class="card-name">Karim Bouazizi</div>
              <div class="card-job">Chauffagiste & Sanitaire · Ariana</div>
              <div class="card-rating">★ 4.7 (19 avis) · 3.5 km</div>
            </div>
          </div>
          <div class="status-tag-green" style="background:#eff6ff; color:#1d4ed8; border-color:#bfdbfe;">● DISPO DÈS 14H</div>
        </div>
        <div style="flex:1;"></div>
        <div class="home-bar"></div>
      </div>
    </div>
  </div>

  <div class="flow-arrow">➔</div>

  <!-- PHONE 2 -->
  <div class="phone-col">
    <div class="step-pill">Étape 02 · Profil & Confiance</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner">
        <div class="status-bar" style="color:#ffffff; position:absolute; top:0; left:0; right:0;">
          <span>09:41</span>
          <span>5G 100%</span>
        </div>
        <div class="profile-banner">
          <div class="back-btn" style="margin-top:28px;">←</div>
          <div style="font-size:18px; margin-top:28px;">⋯</div>
        </div>
        <div class="profile-avatar-wrap">
          <div class="profile-avatar">HM</div>
          <div class="p-name">Hédi Mejri</div>
          <div class="p-trade">Plombier Qualifié · 15 ans exp.</div>
          <div class="trust-pill">✓ Identité & Téléphone vérifiés par SMS OTP</div>
        </div>
        <div class="review-box">
          <div class="review-head">
            <span style="font-size:13px; font-weight:700; color:#0f172a;">Avis récents (Salma B.)</span>
            <span style="font-size:13px; font-weight:800; color:#d97706;">★ 5.0 / 5</span>
          </div>
          <div class="review-quote">
            « Arrivé en 40 min pour réparer une fuite critique de chauffe-eau. Travail soigné et tarif très honnête. »
          </div>
        </div>
        <div class="btn-call">📞 Appel Direct (1-Tap)</div>
        <div class="btn-wa">💬 Discuter sur WhatsApp</div>
        <div style="flex:1;"></div>
        <div class="home-bar"></div>
      </div>
    </div>
  </div>

  <div class="flow-arrow">➔</div>

  <!-- PHONE 3 -->
  <div class="phone-col">
    <div class="step-pill">Étape 03 · Contact Direct Natif</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner" style="background:#0b1120;">
        <div class="status-bar dark">
          <span>09:42</span>
          <span>5G 100%</span>
        </div>
        <div class="call-screen">
          <div class="call-top">
            <div class="call-avatar">HM</div>
            <div class="call-name">Hédi Mejri</div>
            <div class="call-phone">+216 98 456 789</div>
            <div class="call-status">Appel vocal en cours...</div>
          </div>
          <div class="call-badge">
            ⚡ Connexion directe opérateur GSM · 0 commission
          </div>
          <div class="end-btn">✕</div>
        </div>
        <div class="home-bar dark"></div>
      </div>
    </div>
  </div>

  <div class="flow-arrow">➔</div>

  <!-- PHONE 4 -->
  <div class="phone-col">
    <div class="step-pill">Étape 04 · Notation & Avis Vérifié</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner">
        <div class="status-bar dark" style="background:#1e293b;">
          <span>09:45</span>
          <span>5G 100%</span>
        </div>
        <div class="rating-screen">
          <div class="rating-modal">
            <div class="grab-handle"></div>
            <div style="font-size:18px; font-weight:800; color:#0f172a;">Noter l'artisan</div>
            <div style="font-size:13px; color:#64748b; margin-top:2px;">Intervention terminée avec Hédi Mejri</div>
            <div class="star-row">★★★★★</div>
            <div style="font-size:13px; font-weight:700; color:#d97706;">5.0 / 5 · Prestation Exemplaire</div>
            <div class="tags-row">
              <span class="chip active" style="font-size:11px; padding:4px 10px;">✓ Ponctuel</span>
              <span class="chip active" style="font-size:11px; padding:4px 10px;">✓ Prix Juste</span>
              <span class="chip active" style="font-size:11px; padding:4px 10px;">✓ Soigné</span>
            </div>
            <div class="review-text-input">
              « Intervention rapide et impeccable. Fuite résolue rapidement sans mauvaise surprise. Je recommande vivement ! »
            </div>
            <div class="btn-submit">✓ Publier mon avis vérifié</div>
          </div>
        </div>
        <div class="home-bar"></div>
      </div>
    </div>
  </div>
</div>

</body>
</html>"""
    render_html(html, "week3_assets/flow_happy_path.png", 2400, 992)

# =============================================================================
# 2. FAILURE STATES & RECOVERY (SLIDE 6)
# =============================================================================
def generate_failure_states():
    html = """<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 2400px;
    height: 992px;
    background: #f8fafc;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    display: flex;
    flex-direction: column;
    padding: 24px 80px;
    overflow: hidden;
  }
  .stage-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    border-bottom: 1px solid #e2e8f0;
    padding-bottom: 12px;
  }
  .stage-title {
    font-size: 26px;
    font-weight: 800;
    color: #0f172a;
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .stage-badge {
    background: #d97706;
    color: #fff;
    font-size: 13px;
    font-weight: 700;
    padding: 4px 12px;
    border-radius: 6px;
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }
  .stage-sub {
    font-size: 16px;
    color: #64748b;
    font-weight: 500;
  }
  .phones-row {
    display: flex;
    justify-content: space-around;
    align-items: center;
    flex: 1;
  }
  .phone-col {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 12px;
  }
  .step-pill {
    padding: 6px 20px;
    border-radius: 20px;
    font-size: 14.5px;
    font-weight: 800;
    box-shadow: 0 2px 6px rgba(0,0,0,0.06);
    display: flex;
    align-items: center;
    gap: 6px;
  }
  .step-pill.amber { background: #fef3c7; color: #b45309; border: 1.5px solid #f59e0b; }
  .step-pill.blue { background: #eff6ff; color: #1d4ed8; border: 1.5px solid #3b82f6; }
  .step-pill.red { background: #fef2f2; color: #b91c1c; border: 1.5px solid #ef4444; }

  .phone-chassis {
    width: 540px;
    height: 820px;
    background: #0f172a;
    border-radius: 48px;
    padding: 10px;
    box-shadow: 0 20px 45px -10px rgba(15, 23, 42, 0.25), 0 0 0 2px #334155;
    display: flex;
    flex-direction: column;
    position: relative;
  }
  .phone-inner {
    width: 100%;
    height: 100%;
    background: #ffffff;
    border-radius: 40px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    position: relative;
  }
  .status-bar {
    height: 42px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 28px;
    font-size: 13px;
    font-weight: 700;
    color: #0f172a;
    z-index: 10;
  }
  .island {
    width: 110px;
    height: 24px;
    background: #000000;
    border-radius: 20px;
    position: absolute;
    top: 9px;
    left: 50%;
    transform: translateX(-50%);
    z-index: 20;
  }
  .home-bar {
    width: 130px;
    height: 4.5px;
    background: #0f172a;
    border-radius: 4px;
    margin: 8px auto 6px;
  }

  /* PHONE 1: BUSY */
  .alert-banner {
    margin: 12px 18px;
    background: #fef3c7;
    border: 2px solid #f59e0b;
    border-radius: 16px;
    padding: 14px 16px;
  }
  .alert-title { font-size: 14.5px; font-weight: 800; color: #92400e; display: flex; align-items: center; gap: 8px; }
  .alert-desc { font-size: 12.5px; color: #78350f; line-height: 1.45; margin-top: 6px; }

  .disabled-call-btn {
    margin: 8px 18px;
    background: #e2e8f0;
    color: #94a3b8;
    border: 1.5px solid #cbd5e1;
    border-radius: 14px;
    padding: 14px;
    text-align: center;
    font-size: 14.5px;
    font-weight: 700;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
  }
  .recovery-card {
    margin: 14px 18px;
    background: #eff6ff;
    border: 2px solid #60a5fa;
    border-radius: 18px;
    padding: 16px;
  }
  .rec-badge { font-size: 11px; font-weight: 800; color: #1e40af; text-transform: uppercase; letter-spacing: 0.05em; }
  .rec-name { font-size: 16px; font-weight: 800; color: #0f172a; margin-top: 4px; }
  .rec-details { font-size: 13px; color: #475569; margin-top: 2px; }
  .rec-btn {
    margin-top: 12px;
    background: #2563eb;
    color: #ffffff;
    border-radius: 12px;
    padding: 12px;
    text-align: center;
    font-size: 14px;
    font-weight: 700;
  }

  /* PHONE 2: EMPTY STATE */
  .empty-wrap {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 20px 28px;
    text-align: center;
  }
  .empty-icon-circ {
    width: 88px;
    height: 88px;
    border-radius: 50%;
    background: #eff6ff;
    border: 2.5px dashed #3b82f6;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 38px;
    margin-bottom: 16px;
  }
  .empty-h1 { font-size: 19px; font-weight: 800; color: #0f172a; }
  .empty-p { font-size: 13.5px; color: #64748b; line-height: 1.45; margin-top: 6px; max-width: 380px; }
  .empty-action-1 {
    width: 100%;
    background: #02569b;
    color: #ffffff;
    border-radius: 14px;
    padding: 14px;
    text-align: center;
    font-size: 14.5px;
    font-weight: 700;
    margin-top: 24px;
    box-shadow: 0 4px 12px rgba(2, 86, 155, 0.2);
  }
  .empty-action-2 {
    width: 100%;
    background: #ffffff;
    color: #02569b;
    border: 1.5px solid #02569b;
    border-radius: 14px;
    padding: 13px;
    text-align: center;
    font-size: 14px;
    font-weight: 700;
    margin-top: 10px;
  }

  /* PHONE 3: DISPUTE */
  .dispute-wrap {
    padding: 16px 20px;
    flex: 1;
    display: flex;
    flex-direction: column;
  }
  .dispute-h1 { font-size: 20px; font-weight: 800; color: #b91c1c; display: flex; align-items: center; gap: 8px; }
  .dispute-sub { font-size: 13px; color: #64748b; margin-top: 4px; }
  .reasons-box {
    margin: 14px 0;
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
  .reason-item {
    background: #f8fafc;
    border: 1.5px solid #e2e8f0;
    border-radius: 12px;
    padding: 10px 14px;
    font-size: 13px;
    font-weight: 600;
    color: #1e293b;
    display: flex;
    align-items: center;
    gap: 10px;
  }
  .reason-item.checked {
    background: #fef2f2;
    border-color: #f87171;
    color: #991b1b;
  }
  .dispute-textarea {
    background: #f8fafc;
    border: 1.5px solid #cbd5e1;
    border-radius: 14px;
    padding: 12px;
    font-size: 12.5px;
    color: #1e293b;
    line-height: 1.4;
    height: 80px;
    margin-bottom: 10px;
  }
  .photo-btn {
    border: 1.5px dashed #cbd5e1;
    border-radius: 12px;
    padding: 10px;
    text-align: center;
    font-size: 12.5px;
    font-weight: 600;
    color: #64748b;
    margin-bottom: 14px;
  }
  .btn-submit-dispute {
    background: #dc2626;
    color: #ffffff;
    border-radius: 14px;
    padding: 14px;
    text-align: center;
    font-size: 14.5px;
    font-weight: 800;
    box-shadow: 0 4px 12px rgba(220, 38, 38, 0.25);
  }
</style>
</head>
<body>

<div class="stage-header">
  <div class="stage-title">
    <span class="stage-badge">Gestion des Exceptions</span>
    Pannes, Cas Limites & Recours Utilisateur (When Things Fail)
  </div>
  <div class="stage-sub">Résilience UX : prévention de l'abandon, alternatives intelligentes & résolution des litiges</div>
</div>

<div class="phones-row">
  <!-- CASE 1 -->
  <div class="phone-col">
    <div class="step-pill amber">Cas 01 · Artisan Indisponible (Occupé)</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner">
        <div class="status-bar"><span>09:41</span><span>5G 100%</span></div>
        <div style="padding:10px 18px; display:flex; align-items:center; gap:12px; border-bottom:1px solid #e2e8f0;">
          <div style="width:48px; height:48px; border-radius:50%; background:#fef3c7; color:#b45309; font-weight:800; font-size:18px; display:flex; align-items:center; justify-content:center; border:2px solid #f59e0b;">AG</div>
          <div>
            <div style="font-size:16px; font-weight:800; color:#0f172a;">Amira Gharbi</div>
            <div style="font-size:12.5px; color:#64748b;">Climatisation & Froid · Sfax</div>
          </div>
        </div>
        <div class="alert-banner">
          <div class="alert-title">⚠️ ARTISAN EN INTERVENTION</div>
          <div class="alert-desc">Amira a basculé son statut sur "Occupé" pour honorer un chantier en cours. Les appels directs sont temporairement suspendus.</div>
        </div>
        <div class="disabled-call-btn">🚫 Appel Direct Désactivé</div>
        <div class="recovery-card">
          <div class="rec-badge">💡 Alternative Disponible à Proximité</div>
          <div class="rec-name">Sami Koubaa</div>
          <div class="rec-details">Frigoriste & Climatisation · Sfax Ville (2.1 km)<br>★ 4.8 (26 avis) · <strong>Disponible de suite</strong></div>
          <div class="rec-btn">Voir Sami Koubaa (1-Tap) ➔</div>
        </div>
        <div style="flex:1;"></div>
        <div class="home-bar"></div>
      </div>
    </div>
  </div>

  <!-- CASE 2 -->
  <div class="phone-col">
    <div class="step-pill blue">Cas 02 · Zone sans Résultat (Empty State)</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner">
        <div class="status-bar"><span>09:41</span><span>5G 100%</span></div>
        <div style="padding:10px 18px; border-bottom:1px solid #e2e8f0;">
          <div style="background:#f1f5f9; border:1px solid #cbd5e1; border-radius:12px; padding:10px 14px; font-size:13.5px; color:#0f172a; font-weight:600;">
            🔍 Serrurier à Siliana
          </div>
        </div>
        <div class="empty-wrap">
          <div class="empty-icon-circ">📍</div>
          <div class="empty-h1">Aucun artisan dans cette zone</div>
          <div class="empty-p">Aucun serrurier n'est actuellement disponible dans un rayon de 5 km autour de Siliana Ville.</div>
          <div class="empty-action-1">⚡ Élargir la recherche à 30 km</div>
          <div class="empty-action-2">🔔 M'alerter par SMS dès qu'un artisan arrive</div>
        </div>
        <div class="home-bar"></div>
      </div>
    </div>
  </div>

  <!-- CASE 3 -->
  <div class="phone-col">
    <div class="step-pill red">Cas 03 · Litige & Signalement Post-Prestation</div>
    <div class="phone-chassis">
      <div class="island"></div>
      <div class="phone-inner">
        <div class="status-bar"><span>09:45</span><span>5G 100%</span></div>
        <div class="dispute-wrap">
          <div class="dispute-h1">🚩 Signaler un Problème</div>
          <div class="dispute-sub">Intervention du 18 Nov. avec Hédi Mejri (Plomberie)</div>
          <div class="reasons-box">
            <div class="reason-item checked">☑ Travail non conforme ou malfaçon</div>
            <div class="reason-item">☐ Non-respect du tarif annoncé</div>
            <div class="reason-item">☐ Absence injustifiée au rendez-vous</div>
          </div>
          <div class="dispute-textarea">
            « La fuite du chauffe-eau persiste après le passage de l'artisan. Il ne décroche plus mes appels de suivi... »
          </div>
          <div class="photo-btn">📷 Joindre une photo du constat (Optionnel)</div>
          <div class="btn-submit-dispute">Transmettre le signalement</div>
          <div style="font-size:11px; color:#64748b; text-align:center; margin-top:8px;">
            🔒 Prise en charge sous 24h ouvrées pour modération
          </div>
        </div>
        <div class="home-bar"></div>
      </div>
    </div>
  </div>
</div>

</body>
</html>"""
    render_html(html, "week3_assets/flow_failure_states.png", 2400, 992)

# =============================================================================
# 3. ERGONOMICS ANNOTATED SCREEN (SLIDE 7)
# =============================================================================
def generate_ergo_annotated():
    html = """<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 2400px;
    height: 992px;
    background: #f8fafc;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    display: flex;
    flex-direction: column;
    padding: 24px 60px;
    overflow: hidden;
  }
  .stage-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;
    border-bottom: 1px solid #e2e8f0;
    padding-bottom: 12px;
  }
  .stage-title {
    font-size: 26px;
    font-weight: 800;
    color: #0f172a;
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .stage-badge {
    background: #10b981;
    color: #fff;
    font-size: 13px;
    font-weight: 700;
    padding: 4px 12px;
    border-radius: 6px;
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }
  .stage-sub {
    font-size: 16px;
    color: #64748b;
    font-weight: 500;
  }
  .ergo-stage {
    display: flex;
    align-items: center;
    justify-content: space-between;
    flex: 1;
    position: relative;
    padding: 0 40px;
  }
  .col-cards {
    display: flex;
    flex-direction: column;
    gap: 20px;
    width: 620px;
    z-index: 5;
  }
  .ergo-card {
    background: #ffffff;
    border: 1.8px solid #cbd5e1;
    border-radius: 18px;
    padding: 18px 20px;
    box-shadow: 0 6px 18px rgba(0,0,0,0.06);
    position: relative;
  }
  .ergo-tag {
    font-size: 11.5px;
    font-weight: 800;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    margin-bottom: 4px;
    display: flex;
    align-items: center;
    gap: 6px;
  }
  .ergo-card.blue .ergo-tag { color: #02569b; }
  .ergo-card.blue { border-left: 6px solid #02569b; }
  
  .ergo-card.green .ergo-tag { color: #059669; }
  .ergo-card.green { border-left: 6px solid #10b981; }

  .ergo-card.amber .ergo-tag { color: #b45309; }
  .ergo-card.amber { border-left: 6px solid #f59e0b; }

  .ergo-card.purple .ergo-tag { color: #7c3aed; }
  .ergo-card.purple { border-left: 6px solid #8b5cf6; }

  .ergo-card.red .ergo-tag { color: #dc2626; }
  .ergo-card.red { border-left: 6px solid #ef4444; }

  .ergo-card.teal .ergo-tag { color: #0f766e; }
  .ergo-card.teal { border-left: 6px solid #14b8a6; }

  .ergo-title {
    font-size: 16px;
    font-weight: 800;
    color: #0f172a;
    margin-bottom: 6px;
  }
  .ergo-desc {
    font-size: 13px;
    color: #475569;
    line-height: 1.45;
  }

  /* Center Phone */
  .center-phone {
    width: 520px;
    height: 820px;
    background: #0f172a;
    border-radius: 48px;
    padding: 10px;
    box-shadow: 0 25px 60px -15px rgba(15, 23, 42, 0.35), 0 0 0 2px #334155;
    position: relative;
    z-index: 10;
  }
  .phone-inner {
    width: 100%;
    height: 100%;
    background: #ffffff;
    border-radius: 40px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    position: relative;
  }
  .status-bar {
    height: 42px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 28px;
    font-size: 13px;
    font-weight: 700;
    color: #ffffff;
    z-index: 20;
    position: absolute;
    top: 0; left: 0; right: 0;
  }
  .island {
    width: 110px;
    height: 24px;
    background: #000000;
    border-radius: 20px;
    position: absolute;
    top: 9px;
    left: 50%;
    transform: translateX(-50%);
    z-index: 30;
  }
  .home-bar {
    width: 130px;
    height: 4.5px;
    background: #0f172a;
    border-radius: 4px;
    margin: 8px auto 6px;
  }
</style>
</head>
<body>

<div class="stage-header">
  <div class="stage-title">
    <span class="stage-badge">Validation Ergonomique</span>
    Analyse de l'Interface selon les 8 Critères de Bastien & Scapin
  </div>
  <div class="stage-sub">Audit UX concret sur la fiche profil artisan et les mécanismes de mise en relation directe</div>
</div>

<div class="ergo-stage">
  <!-- LEFT COLUMN CARDS -->
  <div class="col-cards">
    <div class="ergo-card blue">
      <div class="ergo-tag">CRITÈRE 1 · GUIDAGE & INCITATION</div>
      <div class="ergo-title">Orientation Immédiate & Actions Univoques</div>
      <div class="ergo-desc">Boutons d'action saillants aux couleurs standardisées (Bleu = Appel vocal, Vert = WhatsApp). L'utilisateur sait immédiatement comment déclencher le contact sans hésitation.</div>
    </div>

    <div class="ergo-card green">
      <div class="ergo-tag">CRITÈRE 2 · CHARGE DE TRAVAIL MINIMALE</div>
      <div class="ergo-title">Mise en Relation en 1-Tap Sans Formulaire</div>
      <div class="ergo-desc">Élimination des formulaires fastidieux de devis. La bascule vers le composeur d'appel ou la conversation WhatsApp réduit l'effort cognitif et le nombre de clics à son strict minimum.</div>
    </div>

    <div class="ergo-card amber">
      <div class="ergo-tag">CRITÈRE 3 · CONTRÔLE UTILISATEUR EXPLICITE</div>
      <div class="ergo-title">Interrupteur de Disponibilité Artisan & Annulation</div>
      <div class="ergo-desc">L'artisan maîtrise sa visibilité avec un switch "Disponible / Occupé" instantané. Le client peut interrompre l'appel à tout moment via le dialer natif.</div>
    </div>
  </div>

  <!-- CENTER PHONE -->
  <div class="center-phone">
    <div class="island"></div>
    <div class="phone-inner">
      <div class="status-bar"><span>09:41</span><span>5G 100%</span></div>
      
      <!-- Profile Header -->
      <div style="background: linear-gradient(135deg, #02569b, #1e40af); height: 130px; padding: 45px 20px 0; color:#fff; display:flex; justify-content:space-between;">
        <span style="font-size:20px; font-weight:bold;">← Profil</span>
        <span style="font-size:18px;">⋯</span>
      </div>

      <div style="margin-top:-50px; display:flex; flex-direction:column; align-items:center;">
        <div style="width:90px; height:90px; border-radius:50%; background:#ffffff; border:4px solid #ffffff; box-shadow:0 6px 16px rgba(0,0,0,0.15); display:flex; align-items:center; justify-content:center; font-size:32px; font-weight:800; color:#02569b;">HM</div>
        <div style="font-size:21px; font-weight:800; color:#0f172a; margin-top:6px;">Hédi Mejri</div>
        <div style="font-size:13.5px; color:#64748b; font-weight:600;">Plombier Sanitaire Qualifié · 15 ans exp.</div>
        <div style="background:#f0fdf4; border:1px solid #86efac; color:#15803d; font-size:12px; font-weight:700; padding:4px 14px; border-radius:12px; margin-top:8px;">
          ✓ Numéro vérifié par SMS OTP · Ben Arous
        </div>
      </div>

      <!-- Live Toggle status pill -->
      <div style="margin:14px 20px; background:#f8fafc; border:1.5px solid #e2e8f0; border-radius:14px; padding:10px 16px; display:flex; justify-content:space-between; align-items:center;">
        <div>
          <div style="font-size:11px; font-weight:700; color:#64748b; text-transform:uppercase;">Statut d'intervention</div>
          <div style="font-size:13.5px; font-weight:800; color:#15803d;">● Disponible immédiatement</div>
        </div>
        <div style="width:44px; height:24px; background:#10b981; border-radius:12px; position:relative;">
          <div style="width:20px; height:20px; background:#fff; border-radius:50%; position:absolute; top:2px; right:2px;"></div>
        </div>
      </div>

      <!-- Action Buttons -->
      <div style="margin:6px 20px 4px; background:#02569b; color:#fff; border-radius:14px; padding:15px; text-align:center; font-size:15px; font-weight:800; box-shadow:0 4px 14px rgba(2, 86, 155, 0.3);">
        📞 Appel Direct (1-Tap GSM)
      </div>
      <div style="margin:4px 20px 10px; background:#16a34a; color:#fff; border-radius:14px; padding:15px; text-align:center; font-size:15px; font-weight:800; box-shadow:0 4px 14px rgba(22, 163, 74, 0.25);">
        💬 Discuter sur WhatsApp
      </div>

      <!-- Ratings box -->
      <div style="margin:0 20px; background:#f8fafc; border:1.5px solid #e2e8f0; border-radius:14px; padding:12px 14px;">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <span style="font-size:13px; font-weight:700; color:#0f172a;">Avis clients vérifiés (42)</span>
          <span style="font-size:13px; font-weight:800; color:#d97706;">★ 4.9 / 5</span>
        </div>
        <div style="font-size:12px; color:#475569; font-style:italic; margin-top:6px; line-height:1.4;">
          « Arrivé en 40 min pour réparer une fuite de chauffe-eau. Travail très soigné. » — Salma B.
        </div>
      </div>

      <div style="margin-top:8px; text-align:center;">
        <span style="font-size:12px; color:#dc2626; font-weight:600; text-decoration:underline;">🚩 Signaler un litige sur cette prestation</span>
      </div>

      <div style="flex:1;"></div>
      <div class="home-bar"></div>
    </div>
  </div>

  <!-- RIGHT COLUMN CARDS -->
  <div class="col-cards">
    <div class="ergo-card purple">
      <div class="ergo-tag">CRITÈRE 4 · HOMOGÉNÉITÉ & COHÉRENCE</div>
      <div class="ergo-title">Standards Material Design 3 & Ergonomie Tactile</div>
      <div class="ergo-desc">Composants natifs Flutter respectant les conventions Android/iOS. Zones tactiles d'au moins 48x48 dp pour faciliter l'usage à une main sur smartphone en situation d'urgence.</div>
    </div>

    <div class="ergo-card red">
      <div class="ergo-tag">CRITÈRE 5 · GESTION & PRÉVENTION DES ERREURS</div>
      <div class="ergo-title">Authentification SMS & Signalement Structuré</div>
      <div class="ergo-desc">Validation par SMS OTP pour bannir les faux profils. En cas de litige, formulaire d'alerte avec motifs cochables et protection systématique des deux parties.</div>
    </div>

    <div class="ergo-card teal">
      <div class="ergo-tag">CRITÈRES 6 & 7 · SIGNIFIANCE & ADAPTABILITÉ</div>
      <div class="ergo-title">Codes Visuels Universels (Étoiles, Couleurs, Badges)</div>
      <div class="ergo-desc">Notes 5 étoiles intuitives et badges de couleur explicites (Vert = Disponible, Ambre = Occupé, Rouge = Alerte). Compréhension immédiate quel que soit le niveau numérique.</div>
    </div>
  </div>
</div>

</body>
</html>"""
    render_html(html, "week3_assets/ergo_annotated_screen.png", 2400, 992)

# =============================================================================
# 4. WIREFRAMES FLOW (SLIDE 4)
# =============================================================================
def generate_wireframes():
    html = """<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 2400px;
    height: 992px;
    background: #f1f5f9;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    display: flex;
    flex-direction: column;
    padding: 24px 60px;
    overflow: hidden;
  }
  .stage-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    border-bottom: 1.5px solid #cbd5e1;
    padding-bottom: 12px;
  }
  .stage-title {
    font-size: 26px;
    font-weight: 800;
    color: #0f172a;
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .stage-badge {
    background: #475569;
    color: #fff;
    font-size: 13px;
    font-weight: 700;
    padding: 4px 12px;
    border-radius: 6px;
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }
  .stage-sub {
    font-size: 16px;
    color: #64748b;
    font-weight: 500;
  }
  .phones-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex: 1;
    position: relative;
  }
  .phone-col {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 12px;
  }
  .wf-pill {
    background: #ffffff;
    border: 2px dashed #64748b;
    padding: 6px 18px;
    border-radius: 12px;
    font-size: 14px;
    font-weight: 800;
    color: #1e293b;
  }
  .wf-chassis {
    width: 480px;
    height: 820px;
    background: #ffffff;
    border: 3px solid #334155;
    border-radius: 36px;
    padding: 12px;
    box-shadow: 0 16px 36px rgba(0,0,0,0.08);
    display: flex;
    flex-direction: column;
    position: relative;
  }
  .wf-inner {
    width: 100%;
    height: 100%;
    background: #f8fafc;
    border: 1.5px solid #94a3b8;
    border-radius: 26px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    padding: 14px;
  }
  .wf-bar {
    height: 28px;
    border-bottom: 2px solid #cbd5e1;
    display: flex;
    justify-content: space-between;
    font-size: 12px;
    font-weight: bold;
    color: #64748b;
    margin-bottom: 12px;
  }
  .wf-box {
    border: 2px solid #64748b;
    background: #ffffff;
    border-radius: 10px;
    padding: 10px;
  }
  .wf-box.dashed { border-style: dashed; }
  .wf-box-title { font-size: 14px; font-weight: 800; color: #1e293b; }
  .wf-box-sub { font-size: 11.5px; color: #64748b; margin-top: 2px; }
  .wf-btn {
    border: 2px solid #1e293b;
    background: #e2e8f0;
    border-radius: 10px;
    padding: 12px;
    text-align: center;
    font-size: 13.5px;
    font-weight: 800;
    color: #0f172a;
    margin-top: 8px;
  }
  .wf-grid-2 {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 10px;
    margin-top: 10px;
  }
  .wf-cat-card {
    border: 2px solid #94a3b8;
    background: #ffffff;
    border-radius: 12px;
    padding: 16px 10px;
    text-align: center;
    font-size: 13px;
    font-weight: 800;
    color: #334155;
  }
  .wf-arrow {
    font-size: 26px;
    font-weight: 900;
    color: #64748b;
  }
</style>
</head>
<body>

<div class="stage-header">
  <div class="stage-title">
    <span class="stage-badge">Conception Basse Fidélité</span>
    Maquettes Filaires & Flux Fonctionnel (Balsamiq Wireframes)
  </div>
  <div class="stage-sub">Architecture d'information épurée : navigation en 3 clics et contrôle artisan immédiat</div>
</div>

<div class="phones-row">
  <!-- WF 1 -->
  <div class="phone-col">
    <div class="wf-pill">WF 01 · Choix Métier & Zone</div>
    <div class="wf-chassis">
      <div class="wf-inner">
        <div class="wf-bar"><span>ServiGo [Logo]</span><span>[Profil / Auth]</span></div>
        <div class="wf-box dashed" style="margin-bottom:12px; text-align:center; padding:12px;">
          [ Champ Recherche Métier / Mots-clés ]
        </div>
        <div class="wf-box" style="margin-bottom:10px;">
          <div class="wf-box-title">[ Menu Déroulant : Zone Géographique ]</div>
          <div class="wf-box-sub">Gouvernorat : Grand Tunis / Ariana / Ben Arous</div>
        </div>
        <div style="font-size:12px; font-weight:800; color:#475569; margin:6px 0;">CATÉGORIES POPULAIRES</div>
        <div class="wf-grid-2">
          <div class="wf-cat-card">[ Plomberie ]</div>
          <div class="wf-cat-card">[ Électricité ]</div>
          <div class="wf-cat-card">[ Climatisation ]</div>
          <div class="wf-cat-card">[ Serrurerie ]</div>
        </div>
        <div style="flex:1;"></div>
        <div class="wf-btn">[ Lancer la Recherche ➔ ]</div>
      </div>
    </div>
  </div>

  <div class="wf-arrow">➔</div>

  <!-- WF 2 -->
  <div class="phone-col">
    <div class="wf-pill">WF 02 · Liste Filtrée des Artisans</div>
    <div class="wf-chassis">
      <div class="wf-inner">
        <div class="wf-bar"><span>← Résultats</span><span>Filtres [X]</span></div>
        <div style="display:flex; gap:6px; margin-bottom:10px;">
          <div style="border:1.5px solid #64748b; padding:4px 8px; border-radius:8px; font-size:11px; font-weight:bold;">[Dispo Immédiate]</div>
          <div style="border:1.5px solid #64748b; padding:4px 8px; border-radius:8px; font-size:11px; font-weight:bold;">[Note ★4.5+]</div>
        </div>
        <!-- Card 1 -->
        <div class="wf-box" style="margin-bottom:10px; border:2.5px solid #0f172a;">
          <div style="display:flex; gap:10px; align-items:center;">
            <div style="width:40px; height:40px; border:2px solid #334155; border-radius:50%; display:flex; align-items:center; justify-content:center; font-weight:bold;">[AV]</div>
            <div>
              <div class="wf-box-title">Hédi M. [Plombier]</div>
              <div class="wf-box-sub">Ben Arous · ★ 4.9 (42 avis) · 1.2 km</div>
            </div>
          </div>
          <div style="margin-top:8px; background:#e2e8f0; padding:4px 8px; font-size:11px; font-weight:bold; border-radius:6px; display:inline-block;">[DISPONIBLE DE SUITE]</div>
        </div>
        <!-- Card 2 -->
        <div class="wf-box" style="margin-bottom:10px;">
          <div style="display:flex; gap:10px; align-items:center;">
            <div style="width:40px; height:40px; border:2px solid #334155; border-radius:50%; display:flex; align-items:center; justify-content:center; font-weight:bold;">[AV]</div>
            <div>
              <div class="wf-box-title">Karim B. [Chauffagiste]</div>
              <div class="wf-box-sub">Ariana · ★ 4.7 (18 avis) · 3.5 km</div>
            </div>
          </div>
        </div>
        <div style="flex:1;"></div>
        <div class="wf-btn">[ Voir Fiche Détaillée ]</div>
      </div>
    </div>
  </div>

  <div class="wf-arrow">➔</div>

  <!-- WF 3 -->
  <div class="phone-col">
    <div class="wf-pill">WF 03 · Fiche Profil & 1-Tap</div>
    <div class="wf-chassis">
      <div class="wf-inner">
        <div class="wf-bar"><span>← Retour</span><span>[Partager]</span></div>
        <div class="wf-box dashed" style="height:70px; text-align:center; padding-top:20px; margin-bottom:8px;">
          [ Bannière Métier / Photo Portfolio ]
        </div>
        <div style="text-align:center; margin-bottom:10px;">
          <div style="font-size:16px; font-weight:bold;">Hédi Mejri</div>
          <div style="font-size:12px; color:#64748b;">Plomberie & Chauffage · 15 ans exp.</div>
          <div style="font-size:11px; font-weight:bold; color:#0f172a; margin-top:3px;">[✓ Numéro Vérifié par SMS OTP]</div>
        </div>
        <div class="wf-box" style="margin-bottom:10px;">
          <div class="wf-box-title">[ Avis Vérifiés : ★ 4.9 / 5 ]</div>
          <div class="wf-box-sub">« Intervention très rapide en urgence... »</div>
        </div>
        <div class="wf-btn" style="background:#0f172a; color:#fff;">[ 📞 BOUTON 1-TAP : APPEL VOCAL ]</div>
        <div class="wf-btn">[ 💬 BOUTON 1-TAP : WHATSAPP ]</div>
        <div style="flex:1;"></div>
        <div style="font-size:11px; color:#64748b; text-align:center;">[ Signaler un litige / anomalie ]</div>
      </div>
    </div>
  </div>

  <div class="wf-arrow">➔</div>

  <!-- WF 4 -->
  <div class="phone-col">
    <div class="wf-pill">WF 04 · Espace Artisan (Toggle)</div>
    <div class="wf-chassis">
      <div class="wf-inner">
        <div class="wf-bar"><span>Espace Artisan</span><span>[Déconnexion]</span></div>
        <div class="wf-box" style="margin-bottom:12px; border:2.5px solid #0f172a; text-align:center;">
          <div class="wf-box-title">COMMUTATEUR DE DISPONIBILITÉ</div>
          <div style="margin:10px 0; display:flex; justify-content:center; gap:10px;">
            <div style="background:#0f172a; color:#fff; padding:6px 14px; border-radius:8px; font-size:12px; font-weight:bold;">[ DISPONIBLE ]</div>
            <div style="border:1.5px solid #64748b; padding:6px 14px; border-radius:8px; font-size:12px;">[ OCCUPÉ ]</div>
          </div>
          <div class="wf-box-sub">Interrupteur instantané pour suspendre les sollicitations</div>
        </div>
        <div class="wf-box" style="margin-bottom:10px;">
          <div class="wf-box-title">Statistiques du Profil</div>
          <div class="wf-box-sub">• Appels reçus ce mois : 38<br>• Note moyenne : ★ 4.9 / 5<br>• Avis publiés : 42</div>
        </div>
        <div class="wf-box" style="margin-bottom:10px;">
          <div class="wf-box-title">Informations Métier</div>
          <div class="wf-box-sub">Zones couvertes : Ben Arous, Grand Tunis</div>
        </div>
        <div style="flex:1;"></div>
        <div class="wf-btn">[ Modifier Mon Profil ]</div>
      </div>
    </div>
  </div>
</div>

</body>
</html>"""
    render_html(html, "week3_assets/wireframes_flow.png", 2400, 992)

# =============================================================================
# 5. UML USE CASE DIAGRAM (SLIDE 3)
# =============================================================================
def generate_use_case():
    opts = Options()
    opts.add_argument('--headless')
    opts.add_argument('--window-size=1920,1280')
    opts.add_argument('--force-device-scale-factor=1')
    opts.add_argument('--hide-scrollbars')
    opts.add_argument('--no-sandbox')
    opts.add_argument('--disable-gpu')

    driver = webdriver.Chrome(options=opts)

    html = """<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    background: #e2e8f0;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    padding: 0;
    margin: 0;
  }
  #capture-card {
    width: 1750px;
    height: 1120px;
    background: #f8fafc;
    padding: 24px 36px 30px;
    display: flex;
    flex-direction: column;
    position: relative;
    box-sizing: border-box;
  }
  .header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 2px solid #e2e8f0;
    padding-bottom: 12px;
    margin-bottom: 16px;
    height: 52px;
  }
  .title-wrap {
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .badge {
    background: #02569b;
    color: #fff;
    font-size: 13px;
    font-weight: 800;
    padding: 5px 14px;
    border-radius: 6px;
    letter-spacing: 0.05em;
  }
  .main-title {
    font-size: 24px;
    font-weight: 800;
    color: #0f172a;
  }
  .legend {
    display: flex;
    gap: 24px;
    font-size: 13px;
    font-weight: 700;
    color: #475569;
  }
  .leg-item { display: flex; align-items: center; gap: 8px; }

  /* Diagram area */
  .diagram-area {
    position: relative;
    flex: 1;
    width: 100%;
    height: 980px;
  }

  /* Boundary Box */
  .system-box {
    position: absolute;
    left: 360px;
    right: 360px;
    top: 10px;
    bottom: 25px;
    border: 2.5px solid #02569b;
    border-radius: 24px;
    background: #ffffff;
    box-shadow: 0 10px 25px rgba(2, 86, 155, 0.06);
  }
  .system-title {
    position: absolute;
    top: 14px;
    left: 24px;
    font-size: 15px;
    font-weight: 800;
    color: #02569b;
    text-transform: uppercase;
    letter-spacing: 0.08em;
  }

  /* Actors */
  .actor-card {
    position: absolute;
    width: 270px;
    background: #ffffff;
    border: 2px solid #cbd5e1;
    border-radius: 18px;
    padding: 20px 18px;
    text-align: center;
    box-shadow: 0 6px 18px rgba(0,0,0,0.06);
    z-index: 10;
  }
  .actor-icon {
    width: 64px;
    height: 64px;
    border-radius: 50%;
    margin: 0 auto 10px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 30px;
    border: 2px solid;
  }
  .client-icon { background: #eff6ff; border-color: #3b82f6; color: #1d4ed8; }
  .artisan-icon { background: #fef3c7; border-color: #f59e0b; color: #b45309; }
  .actor-name { font-size: 19px; font-weight: 800; color: #0f172a; }
  .actor-sub { font-size: 12.5px; color: #64748b; margin-top: 4px; line-height: 1.35; }

  .ext-service-box {
    position: absolute;
    width: 270px;
    background: #f1f5f9;
    border: 1.5px dashed #64748b;
    border-radius: 12px;
    padding: 12px 14px;
    font-size: 12px;
    font-weight: 700;
    color: #334155;
    text-align: center;
    z-index: 10;
  }

  /* SVG layer */
  .svg-layer {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    z-index: 5;
    pointer-events: none;
  }
</style>
</head>
<body>

<div id="capture-card">
  <!-- HEADER -->
  <div class="header">
    <div class="title-wrap">
      <span class="badge">UML 2.0</span>
      <span class="main-title">Diagramme Global des Cas d'Utilisation (StarUML)</span>
    </div>
    <div class="legend">
      <div class="leg-item"><span style="width:24px; height:3px; background:#02569b;"></span> Association directe</div>
      <div class="leg-item"><span style="width:24px; height:2px; border-top:2px dashed #2563eb;"></span> &lt;&lt;include&gt;&gt; Obligatoire</div>
      <div class="leg-item"><span style="width:24px; height:2px; border-top:2px dashed #d97706;"></span> &lt;&lt;extend&gt;&gt; Conditionnel</div>
    </div>
  </div>

  <!-- DIAGRAM AREA -->
  <div class="diagram-area">
    <!-- SYSTEM BOUNDARY -->
    <div class="system-box">
      <div class="system-title">Système ServiGo (Application Mobile Flutter)</div>
    </div>

    <!-- CLIENT ACTOR (LEFT) -->
    <div class="actor-card" style="left: 30px; top: 120px;">
      <div class="actor-icon client-icon">👤</div>
      <div class="actor-name">Client</div>
      <div class="actor-sub">Particulier recherchant un artisan qualifié de proximité</div>
    </div>

    <!-- EXTERNAL TELECOM GATEWAY (LEFT BOTTOM) -->
    <div class="ext-service-box" style="left: 30px; top: 620px;">
      «Système Natif Externe»<br>
      <span style="font-size:13px; color:#02569b; font-weight:800;">Passerelle Appel GSM & WhatsApp</span>
    </div>

    <!-- ARTISAN ACTOR (RIGHT) -->
    <div class="actor-card" style="right: 30px; top: 120px;">
      <div class="actor-icon artisan-icon">🔧</div>
      <div class="actor-name">Artisan</div>
      <div class="actor-sub">Prestataire de services (Plombier, Électricien, etc.)</div>
    </div>

    <!-- EXTERNAL FIREBASE SMS (RIGHT BOTTOM) -->
    <div class="ext-service-box" style="right: 30px; top: 620px;">
      «Service Cloud Externe»<br>
      <span style="font-size:13px; color:#15803d; font-weight:800;">Firebase Auth (SMS OTP)</span>
    </div>

    <!-- SVG USE CASES & CONNECTORS -->
    <svg class="svg-layer" viewBox="0 0 1678 970">
      <defs>
        <marker id="arrow-inc" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto">
          <path d="M 0 1 L 10 5 L 0 9 z" fill="#2563eb"/>
        </marker>
        <marker id="arrow-ext" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto">
          <path d="M 0 1 L 10 5 L 0 9 z" fill="#d97706"/>
        </marker>
        <linearGradient id="grad-standard" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="#ffffff"/>
          <stop offset="100%" stop-color="#f0f7ff"/>
        </linearGradient>
      </defs>

      <!-- LINES FROM CLIENT (Center around X=300, Y=200) -->
      <!-- to UC1 (Auth) -->
      <line x1="300" y1="180" x2="610" y2="90" stroke="#02569b" stroke-width="2.5"/>
      <!-- to UC2 (Search) -->
      <line x1="300" y1="210" x2="600" y2="220" stroke="#02569b" stroke-width="2.5"/>
      <!-- to UC3 (Profile) -->
      <line x1="300" y1="240" x2="600" y2="350" stroke="#02569b" stroke-width="2.5"/>
      <!-- to UC4 (Contact) -->
      <line x1="300" y1="270" x2="590" y2="480" stroke="#02569b" stroke-width="2.5"/>
      <!-- to UC6 (Dispute) -->
      <line x1="300" y1="310" x2="610" y2="870" stroke="#02569b" stroke-width="2.5"/>

      <!-- LINES FROM ARTISAN (Center around X=1380, Y=200) -->
      <!-- to UC1 (Auth) -->
      <line x1="1380" y1="180" x2="1070" y2="90" stroke="#02569b" stroke-width="2.5"/>
      <!-- to UC7 (Manage Profile & Toggle) -->
      <line x1="1380" y1="240" x2="1080" y2="740" stroke="#02569b" stroke-width="2.5"/>
      <!-- to UC6 (Dispute) -->
      <line x1="1380" y1="290" x2="1070" y2="870" stroke="#02569b" stroke-width="2.5"/>

      <!-- CONNECTIONS TO EXTERNAL TELECOM -->
      <line x1="300" y1="670" x2="600" y2="500" stroke="#64748b" stroke-width="2" stroke-dasharray="6,4"/>
      <!-- CONNECTIONS TO EXTERNAL FIREBASE SMS -->
      <line x1="1380" y1="670" x2="1050" y2="110" stroke="#64748b" stroke-width="2" stroke-dasharray="6,4"/>

      <!-- <<include>> ARROWS -->
      <!-- UC2 (Rechercher) -> UC3 (Consulter Profil) -->
      <path d="M 840 262 L 840 308" stroke="#2563eb" stroke-width="2" stroke-dasharray="5,4" marker-end="url(#arrow-inc)"/>
      <text x="852" y="288" fill="#2563eb" font-size="12" font-weight="bold">&lt;&lt;include&gt;&gt;</text>

      <!-- UC3 (Consulter Profil) -> UC4 (Contacter 1-Tap) -->
      <path d="M 840 392 L 840 438" stroke="#2563eb" stroke-width="2" stroke-dasharray="5,4" marker-end="url(#arrow-inc)"/>
      <text x="852" y="418" fill="#2563eb" font-size="12" font-weight="bold">&lt;&lt;include&gt;&gt;</text>

      <!-- <<extend>> ARROWS -->
      <!-- UC5 (Avis) extends UC4 (Contacter) -->
      <path d="M 840 572 L 840 528" stroke="#d97706" stroke-width="2" stroke-dasharray="5,4" marker-end="url(#arrow-ext)"/>
      <text x="852" y="555" fill="#d97706" font-size="12" font-weight="bold">&lt;&lt;extend&gt;&gt;</text>

      <!-- UC6 (Litige) extends UC4 (Contacter) -->
      <path d="M 700 840 Q 640 680 730 520" stroke="#d97706" stroke-width="2" stroke-dasharray="5,4" fill="none" marker-end="url(#arrow-ext)"/>
      <text x="615" y="680" fill="#d97706" font-size="12" font-weight="bold">&lt;&lt;extend&gt;&gt;</text>

      <!-- ================= USE CASE OVALS ================= -->
      <!-- UC 1: S'authentifier par SMS OTP -->
      <g transform="translate(840, 90)">
        <ellipse rx="230" ry="38" fill="url(#grad-standard)" stroke="#02569b" stroke-width="2.5" filter="drop-shadow(0 3px 6px rgba(0,0,0,0.06))"/>
        <text y="5" text-anchor="middle" font-size="15" font-weight="800" fill="#0f172a">S'authentifier par SMS OTP (Firebase)</text>
      </g>

      <!-- UC 2: Rechercher Artisans -->
      <g transform="translate(840, 220)">
        <ellipse rx="240" ry="40" fill="url(#grad-standard)" stroke="#02569b" stroke-width="2.5" filter="drop-shadow(0 3px 6px rgba(0,0,0,0.06))"/>
        <text y="-3" text-anchor="middle" font-size="15" font-weight="800" fill="#0f172a">Rechercher des Artisans</text>
        <text y="16" text-anchor="middle" font-size="12" font-weight="600" fill="#64748b">(Filtre par Métier & Gouvernorat)</text>
      </g>

      <!-- UC 3: Consulter Fiche Profil -->
      <g transform="translate(840, 350)">
        <ellipse rx="240" ry="40" fill="url(#grad-standard)" stroke="#02569b" stroke-width="2.5" filter="drop-shadow(0 3px 6px rgba(0,0,0,0.06))"/>
        <text y="-3" text-anchor="middle" font-size="15" font-weight="800" fill="#0f172a">Consulter la Fiche Profil Détaillée</text>
        <text y="16" text-anchor="middle" font-size="12" font-weight="600" fill="#64748b">(Avis, Compétences & Statut Dispo)</text>
      </g>

      <!-- UC 4: Contacter 1-Tap (HIGHLIGHTED) -->
      <g transform="translate(840, 480)">
        <ellipse rx="245" ry="44" fill="#eff6ff" stroke="#2563eb" stroke-width="3" filter="drop-shadow(0 5px 12px rgba(37,99,235,0.18))"/>
        <text y="-4" text-anchor="middle" font-size="16" font-weight="800" fill="#1e40af">Contacter l'Artisan (1-Tap Direct)</text>
        <text y="16" text-anchor="middle" font-size="12.5" font-weight="700" fill="#2563eb">(Appel GSM Natif ou Message WhatsApp)</text>
      </g>

      <!-- UC 5: Déposer un Avis Vérifié -->
      <g transform="translate(840, 610)">
        <ellipse rx="230" ry="38" fill="url(#grad-standard)" stroke="#02569b" stroke-width="2.5" filter="drop-shadow(0 3px 6px rgba(0,0,0,0.06))"/>
        <text y="-3" text-anchor="middle" font-size="15" font-weight="800" fill="#0f172a">Déposer un Avis Vérifié & Note</text>
        <text y="15" text-anchor="middle" font-size="12" font-weight="600" fill="#d97706">(Conditionné au contact effectif)</text>
      </g>

      <!-- UC 7: Gérer Profil & Disponibilité -->
      <g transform="translate(840, 740)">
        <ellipse rx="230" ry="38" fill="url(#grad-standard)" stroke="#02569b" stroke-width="2.5" filter="drop-shadow(0 3px 6px rgba(0,0,0,0.06))"/>
        <text y="-3" text-anchor="middle" font-size="15" font-weight="800" fill="#0f172a">Gérer Profil & Disponibilité</text>
        <text y="15" text-anchor="middle" font-size="12" font-weight="600" fill="#15803d">(Commutateur Disponible / Occupé)</text>
      </g>

      <!-- UC 6: Signaler un Litige -->
      <g transform="translate(840, 870)">
        <ellipse rx="230" ry="38" fill="#fef2f2" stroke="#dc2626" stroke-width="2.5" filter="drop-shadow(0 3px 8px rgba(220,38,38,0.1))"/>
        <text y="-3" text-anchor="middle" font-size="15" font-weight="800" fill="#b91c1c">Signaler un Litige / Incident</text>
        <text y="15" text-anchor="middle" font-size="12" font-weight="600" fill="#ef4444">(Motifs structurés pour modération)</text>
      </g>
    </svg>
  </div>
</div>

</body>
</html>"""

    temp_path = os.path.abspath("temp_uc.html")
    with open(temp_path, "w", encoding="utf-8") as f:
        f.write(html)
        
    driver.get("file:///" + temp_path.replace("\\", "/"))
    time.sleep(1.0)
    
    element = driver.find_element(By.ID, "capture-card")
    out_path = "week3_assets/use_case_diagram.png"
    element.screenshot(out_path)
    driver.quit()
    
    if os.path.exists(temp_path):
        os.remove(temp_path)
        
    print(f"Generated: {out_path} ({os.path.getsize(out_path)} bytes)")

if __name__ == "__main__":
    print("Starting rendering of all 5 assets...")
    generate_happy_path()
    generate_failure_states()
    generate_ergo_annotated()
    generate_wireframes()
    generate_use_case()
    print("ALL 5 ASSETS SUCCESSFULLY RENDERED WITH TOP DESIGN QUALITY!")
