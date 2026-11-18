import os
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE

def build_v3_presentation():
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)
    blank_layout = prs.slide_layouts[6]

    # --- COLOR PALETTE ---
    DARK_BG = RGBColor(11, 17, 32)         # #0B1120 Midnight Slate
    DARK_CARD = RGBColor(22, 30, 49)       # #161E31
    DARK_BORDER = RGBColor(39, 51, 78)     # #27334E
    LIGHT_BG = RGBColor(248, 250, 252)     # #F8FAFC Clean Light
    WHITE = RGBColor(255, 255, 255)
    
    PRIMARY = RGBColor(2, 86, 155)         # #02569B ServiGo Blue
    ACCENT_BLUE = RGBColor(37, 99, 235)    # #2563EB Vibrant Blue
    ACCENT_AMBER = RGBColor(217, 119, 6)   # #D97706 Warm Amber
    ACCENT_GREEN = RGBColor(16, 185, 129)  # #10B981 Emerald Green
    ACCENT_RED = RGBColor(220, 38, 38)     # #DC2626 Coral Red
    
    TEXT_MAIN = RGBColor(15, 23, 42)       # #0F172A Dark Slate
    TEXT_MUTED = RGBColor(100, 116, 139)   # #64748B Slate Gray
    BORDER_LIGHT = RGBColor(226, 232, 240) # #E2E8F0 Soft border

    # --- HEADER HELPER ---
    def add_header(slide, tag, title, slide_idx, total_slides=8):
        # Badge
        tag_shape = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(0.38), Inches(2.4), Inches(0.32))
        tag_shape.fill.solid()
        tag_shape.fill.fore_color.rgb = RGBColor(239, 246, 255)
        tag_shape.line.color.rgb = RGBColor(191, 219, 254)
        tag_shape.line.width = Pt(1)
        tf_tag = tag_shape.text_frame
        tf_tag.vertical_anchor = MSO_ANCHOR.MIDDLE
        p_tag = tf_tag.paragraphs[0]
        p_tag.text = tag.upper()
        p_tag.font.size = Pt(8.5)
        p_tag.font.bold = True
        p_tag.font.color.rgb = ACCENT_BLUE
        p_tag.alignment = PP_ALIGN.CENTER

        # Title
        t_box = slide.shapes.add_textbox(Inches(0.8), Inches(0.72), Inches(10.5), Inches(0.55))
        tf = t_box.text_frame
        tf.word_wrap = True
        tf.margin_left = tf.margin_top = tf.margin_right = tf.margin_bottom = 0
        p = tf.paragraphs[0]
        p.text = title
        p.font.size = Pt(21)
        p.font.bold = True
        p.font.color.rgb = TEXT_MAIN

        # Counter
        num_box = slide.shapes.add_textbox(Inches(11.8), Inches(0.38), Inches(0.8), Inches(0.4))
        tf_n = num_box.text_frame
        tf_n.margin_left = tf_n.margin_top = tf_n.margin_right = tf_n.margin_bottom = 0
        p_n = tf_n.paragraphs[0]
        p_n.text = f"0{slide_idx} / 0{total_slides}"
        p_n.font.size = Pt(11)
        p_n.font.bold = True
        p_n.font.color.rgb = TEXT_MUTED
        p_n.alignment = PP_ALIGN.RIGHT

    # =========================================================================
    # SLIDE 1: TITLE (Dark Minimalist Keynote)
    # =========================================================================
    s1 = prs.slides.add_slide(blank_layout)
    bg1 = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg1.fill.solid()
    bg1.fill.fore_color.rgb = DARK_BG
    bg1.line.fill.background()

    tag1 = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.2), Inches(1.05), Inches(4.5), Inches(0.38))
    tag1.fill.solid()
    tag1.fill.fore_color.rgb = DARK_CARD
    tag1.line.color.rgb = DARK_BORDER
    tag1.line.width = Pt(1)
    tf_tag1 = tag1.text_frame
    tf_tag1.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf_tag1.paragraphs[0]
    p.text = "SUP'COM · DÉVELOPPEMENT MOBILE · SEMAINE 03"
    p.font.size = Pt(9)
    p.font.bold = True
    p.font.color.rgb = ACCENT_AMBER
    p.alignment = PP_ALIGN.CENTER

    t_box1 = s1.shapes.add_textbox(Inches(1.2), Inches(1.7), Inches(11.0), Inches(2.2))
    tf1 = t_box1.text_frame
    tf1.word_wrap = True
    
    p1 = tf1.paragraphs[0]
    p1.text = "ServiGo"
    p1.font.size = Pt(46)
    p1.font.bold = True
    p1.font.color.rgb = WHITE
    p1.space_after = Pt(8)

    p2 = tf1.add_paragraph()
    p2.text = "Diagramme de Cas d'Utilisation, Maquettes & Prototypes Ergonomiques"
    p2.font.size = Pt(20)
    p2.font.color.rgb = RGBColor(186, 230, 253)
    p2.space_after = Pt(12)

    p3 = tf1.add_paragraph()
    p3.text = "Mise en relation directe entre clients et artisans de proximité en Tunisie (Flutter MVP)"
    p3.font.size = Pt(13)
    p3.font.color.rgb = TEXT_MUTED

    deliverables = [
        ("UML Use Case", "Modélisation StarUML"),
        ("Wireframes", "Navigation Basse Fidélité"),
        ("Prototypes UI", "Haute Fidélité Figma"),
        ("Ergonomie", "8 Critères Bastien & Scapin")
    ]
    for i, (head, sub) in enumerate(deliverables):
        pill = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.2 + i*2.78), Inches(4.35), Inches(2.6), Inches(1.05))
        pill.fill.solid()
        pill.fill.fore_color.rgb = DARK_CARD
        pill.line.color.rgb = DARK_BORDER
        pill.line.width = Pt(1.2)
        tf_p = pill.text_frame
        tf_p.vertical_anchor = MSO_ANCHOR.MIDDLE
        tf_p.margin_left = Inches(0.2)
        p_h = tf_p.paragraphs[0]
        p_h.text = head
        p_h.font.size = Pt(13)
        p_h.font.bold = True
        p_h.font.color.rgb = WHITE
        p_s = tf_p.add_paragraph()
        p_s.text = sub
        p_s.font.size = Pt(9.5)
        p_s.font.color.rgb = TEXT_MUTED

    meta_box = s1.shapes.add_textbox(Inches(1.2), Inches(6.1), Inches(11.0), Inches(0.6))
    tf_meta = meta_box.text_frame
    p_m1 = tf_meta.paragraphs[0]
    p_m1.text = "Équipe : Bankaji Ghassen · Manai Nour El Imen · Mnasri Ahmed · Rkik Yassine · Segni Hela · Trabelsi Nour"
    p_m1.font.size = Pt(10)
    p_m1.font.color.rgb = RGBColor(203, 213, 225)
    p_m2 = tf_meta.add_paragraph()
    p_m2.text = "Encadrement : Dr. Maroua Nouioua · SUP'COM Tunis · Novembre 2026"
    p_m2.font.size = Pt(9.5)
    p_m2.font.color.rgb = TEXT_MUTED

    # =========================================================================
    # SLIDE 2: PERIMETRE MVP (3 Clean Pillars)
    # =========================================================================
    s2 = prs.slides.add_slide(blank_layout)
    bg2 = s2.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg2.fill.solid()
    bg2.fill.fore_color.rgb = LIGHT_BG
    bg2.line.fill.background()
    add_header(s2, "Cadrage Produit", "Périmètre du MVP : 2 Acteurs & 3 Piliers", 2)

    cols = [
        ("1. Le Problème Réel", ACCENT_RED, [
            "Bouche-à-oreille opaque & lent",
            "Tarifs & compétences non vérifiés",
            "Artisans invisibles en ligne",
            "Aucun recours en cas de litige"
        ], "CONSTAT"),
        
        ("2. Modèle ServiGo", PRIMARY, [
            "Annuaire géolocalisé de confiance",
            "Deux acteurs : Client & Artisan",
            "Zéro rôle administrateur",
            "Validation automatique par SMS"
        ], "ARCHITECTURE"),
        
        ("3. Le Parcours 1-Tap", ACCENT_GREEN, [
            "Recherche métier & gouvernorat",
            "Profils avec avis vérifiés post-contact",
            "Appel direct & WhatsApp immédiat",
            "Commutateur Disponible / Occupé"
        ], "EXPÉRIENCE")
    ]

    for idx, (title, col_accent, items, tag) in enumerate(cols):
        card = s2.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + idx*3.95), Inches(1.55), Inches(3.75), Inches(5.2))
        card.fill.solid()
        card.fill.fore_color.rgb = WHITE
        card.line.color.rgb = BORDER_LIGHT
        card.line.width = Pt(1.5)
        
        top_bar = s2.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + idx*3.95), Inches(1.55), Inches(3.75), Inches(0.12))
        top_bar.fill.solid()
        top_bar.fill.fore_color.rgb = col_accent
        top_bar.line.fill.background()

        tf_c = card.text_frame
        tf_c.margin_left = tf_c.margin_right = tf_c.margin_top = Inches(0.3)
        
        p_tag = tf_c.paragraphs[0]
        p_tag.text = tag
        p_tag.font.size = Pt(8.5)
        p_tag.font.bold = True
        p_tag.font.color.rgb = col_accent
        
        p_title = tf_c.add_paragraph()
        p_title.text = title
        p_title.font.size = Pt(15)
        p_title.font.bold = True
        p_title.font.color.rgb = TEXT_MAIN
        p_title.space_after = Pt(22)

        for itm in items:
            p_itm = tf_c.add_paragraph()
            p_itm.text = f"•  {itm}"
            p_itm.font.size = Pt(11)
            p_itm.font.color.rgb = TEXT_MAIN
            p_itm.space_after = Pt(14)

    # =========================================================================
    # SLIDE 3: PARTIE 1 - DIAGRAMME USE CASE (STARUML)
    # =========================================================================
    s3 = prs.slides.add_slide(blank_layout)
    bg3 = s3.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg3.fill.solid()
    bg3.fill.fore_color.rgb = LIGHT_BG
    bg3.line.fill.background()
    add_header(s3, "Partie 1 · Spécification UML", "Diagramme de Cas d'Utilisation Global (StarUML)", 3)

    uc_path = "week3_assets/use_case_diagram.png"
    if os.path.exists(uc_path):
        s3.shapes.add_picture(uc_path, Inches(0.8), Inches(1.35), Inches(8.75), Inches(5.6))

    side_c = s3.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(9.8), Inches(1.35), Inches(2.75), Inches(5.6))
    side_c.fill.solid()
    side_c.fill.fore_color.rgb = WHITE
    side_c.line.color.rgb = BORDER_LIGHT
    side_c.line.width = Pt(1.5)

    tf_s = side_c.text_frame
    tf_s.margin_left = tf_s.margin_right = tf_s.margin_top = Inches(0.25)
    
    p = tf_s.paragraphs[0]
    p.text = "POINTS CLÉS UML"
    p.font.size = Pt(10)
    p.font.bold = True
    p.font.color.rgb = PRIMARY
    p.space_after = Pt(12)

    points = [
        ("Acteur Client", "Recherche, consultation profil, contact 1-tap et notation."),
        ("Acteur Artisan", "Gestion du profil métier et switch de disponibilité."),
        ("Relations <<include>>", "L'affichage profil et le contact découlent de la recherche."),
        ("Relations <<extend>>", "Notation et signalement autorisés uniquement après contact."),
        ("Systèmes Externes", "Firebase SMS (OTP) et passerelles Appel/WhatsApp.")
    ]
    for h, desc in points:
        p_h = tf_s.add_paragraph()
        p_h.text = f"✓  {h}"
        p_h.font.size = Pt(9.5)
        p_h.font.bold = True
        p_h.font.color.rgb = TEXT_MAIN

        p_d = tf_s.add_paragraph()
        p_d.text = desc
        p_d.font.size = Pt(8.5)
        p_d.font.color.rgb = TEXT_MUTED
        p_d.space_after = Pt(8)

    # =========================================================================
    # SLIDE 4: PARTIE 2 - MAQUETTES FILAIRES (WIREFRAMES)
    # =========================================================================
    s4 = prs.slides.add_slide(blank_layout)
    bg4 = s4.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg4.fill.solid()
    bg4.fill.fore_color.rgb = LIGHT_BG
    bg4.line.fill.background()
    add_header(s4, "Partie 2 · Conception Basse Fidélité", "Maquettes Filaires & Flux de Navigation (Balsamiq)", 4)

    wf_path = "week3_assets/wireframes_flow.png"
    if os.path.exists(wf_path):
        s4.shapes.add_picture(wf_path, Inches(0.8), Inches(1.35), Inches(11.733), Inches(4.85))

    b_items = [
        ("⚡ 1-Tap Direct", "Appel vocal ou message WhatsApp immédiat sans formulaire lourd."),
        ("🧭 Guidage Visuel", "Catégorisation claire par métiers et filtrage par zone géographique."),
        ("🔄 Maîtrise Artisan", "Interrupteur instantané pour suspendre les sollicitations en intervention.")
    ]
    for b_idx, (b_title, b_desc) in enumerate(b_items):
        badge = s4.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + b_idx*3.95), Inches(6.35), Inches(3.8), Inches(0.75))
        badge.fill.solid()
        badge.fill.fore_color.rgb = WHITE
        badge.line.color.rgb = BORDER_LIGHT
        badge.line.width = Pt(1.2)
        tf_b = badge.text_frame
        tf_b.vertical_anchor = MSO_ANCHOR.MIDDLE
        tf_b.margin_left = tf_b.margin_right = Inches(0.18)
        p_bt = tf_b.paragraphs[0]
        p_bt.text = b_title
        p_bt.font.size = Pt(10)
        p_bt.font.bold = True
        p_bt.font.color.rgb = PRIMARY
        p_bd = tf_b.add_paragraph()
        p_bd.text = b_desc
        p_bd.font.size = Pt(8.5)
        p_bd.font.color.rgb = TEXT_MUTED

    # =========================================================================
    # SLIDE 5: PARTIE 3 - PROTOTYPE STEP-BY-STEP (HAPPY PATH)
    # =========================================================================
    s5 = prs.slides.add_slide(blank_layout)
    bg5 = s5.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg5.fill.solid()
    bg5.fill.fore_color.rgb = LIGHT_BG
    bg5.line.fill.background()
    add_header(s5, "Partie 3 · Prototypes Haute Fidélité", "Parcours Prototype Étape par Étape : Le Happy Path", 5)

    happy_path = "week3_assets/flow_happy_path.png"
    if os.path.exists(happy_path):
        s5.shapes.add_picture(happy_path, Inches(0.8), Inches(1.35), Inches(11.733), Inches(4.85))

    s5_pills = [
        ("1. Découverte Immédiate", "Recherche par métier & gouvernorat sans inscription obligatoire préalable."),
        ("2. Contact 1-Tap Natif", "Bascule directe vers le téléphone ou WhatsApp sans intermédiaire."),
        ("3. Confiance Post-Contact", "Avis et notes 5 étoiles certifiés possibles uniquement après échange réel.")
    ]
    for p_idx, (p_title, p_desc) in enumerate(s5_pills):
        badge = s5.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + p_idx*3.95), Inches(6.35), Inches(3.8), Inches(0.75))
        badge.fill.solid()
        badge.fill.fore_color.rgb = WHITE
        badge.line.color.rgb = BORDER_LIGHT
        badge.line.width = Pt(1.2)
        tf_bp = badge.text_frame
        tf_bp.vertical_anchor = MSO_ANCHOR.MIDDLE
        tf_bp.margin_left = tf_bp.margin_right = Inches(0.18)
        p_pt = tf_bp.paragraphs[0]
        p_pt.text = p_title
        p_pt.font.size = Pt(10)
        p_pt.font.bold = True
        p_pt.font.color.rgb = ACCENT_BLUE
        p_pd = tf_bp.add_paragraph()
        p_pd.text = p_desc
        p_pd.font.size = Pt(8.5)
        p_pd.font.color.rgb = TEXT_MUTED

    # =========================================================================
    # SLIDE 6: PARTIE 3 - PROTOTYPE FAILURE STATES & EDGES (WHEN THINGS FAIL)
    # =========================================================================
    s6 = prs.slides.add_slide(blank_layout)
    bg6 = s6.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg6.fill.solid()
    bg6.fill.fore_color.rgb = LIGHT_BG
    bg6.line.fill.background()
    add_header(s6, "Gestion des Pannes & Litiges", "Cas d'Échec & Recours de l'App (When Things Fail)", 6)

    fail_path = "week3_assets/flow_failure_states.png"
    if os.path.exists(fail_path):
        s6.shapes.add_picture(fail_path, Inches(0.8), Inches(1.35), Inches(11.733), Inches(4.85))

    s6_pills = [
        ("⚠️ Artisan Indisponible", "Bannière explicite d'artisan complet + suggestion immédiate d'un profil proche."),
        ("🔍 0 Résultat / Zone Vide", "Prévention de l'abandon utilisateur avec élargissement du rayon de recherche à 30 km."),
        ("🚩 Litige & Malfaçon", "Formulaire structuré de signalement avec motifs cochables pour protéger les deux parties.")
    ]
    for p_idx, (p_title, p_desc) in enumerate(s6_pills):
        badge = s6.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + p_idx*3.95), Inches(6.35), Inches(3.8), Inches(0.75))
        badge.fill.solid()
        badge.fill.fore_color.rgb = WHITE
        badge.line.color.rgb = BORDER_LIGHT
        badge.line.width = Pt(1.2)
        tf_bp = badge.text_frame
        tf_bp.vertical_anchor = MSO_ANCHOR.MIDDLE
        tf_bp.margin_left = tf_bp.margin_right = Inches(0.18)
        p_pt = tf_bp.paragraphs[0]
        p_pt.text = p_title
        p_pt.font.size = Pt(10)
        p_pt.font.bold = True
        p_pt.font.color.rgb = ACCENT_RED if "Litige" in p_title else ACCENT_AMBER
        p_pd = tf_bp.add_paragraph()
        p_pd.text = p_desc
        p_pd.font.size = Pt(8.5)
        p_pd.font.color.rgb = TEXT_MUTED

    # =========================================================================
    # SLIDE 7: ERGONOMIE SUR L'INTERFACE (BASTIEN & SCAPIN FIX)
    # =========================================================================
    s7 = prs.slides.add_slide(blank_layout)
    bg7 = s7.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg7.fill.solid()
    bg7.fill.fore_color.rgb = LIGHT_BG
    bg7.line.fill.background()
    add_header(s7, "Qualité Ergonomique", "Validation Ergonomique sur l'Interface (Bastien & Scapin)", 7)

    ergo_ann_path = "week3_assets/ergo_annotated_screen.png"
    if os.path.exists(ergo_ann_path):
        s7.shapes.add_picture(ergo_ann_path, Inches(0.8), Inches(1.35), Inches(11.733), Inches(4.85))

    n_pill = s7.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(6.35), Inches(11.733), Inches(0.75))
    n_pill.fill.solid()
    n_pill.fill.fore_color.rgb = WHITE
    n_pill.line.color.rgb = BORDER_LIGHT
    n_pill.line.width = Pt(1.2)
    tf_np = n_pill.text_frame
    tf_np.vertical_anchor = MSO_ANCHOR.MIDDLE
    tf_np.margin_left = Inches(0.3)
    p_n1 = tf_np.paragraphs[0]
    p_n1.text = "SYNTHÈSE ERGONOMIQUE FORMELLE"
    p_n1.font.size = Pt(9.5)
    p_n1.font.bold = True
    p_n1.font.color.rgb = PRIMARY
    p_n2 = tf_np.add_paragraph()
    p_n2.text = "• 1. Guidage  • 2. Charge minimale  • 3. Contrôle explicite  • 4. Adaptabilité  • 5. Gestion des erreurs  • 6. Cohérence M3  • 7. Signifiance  • 8. Compatibilité"
    p_n2.font.size = Pt(9)
    p_n2.font.color.rgb = TEXT_MUTED

    # =========================================================================
    # SLIDE 8: FEUILLE DE ROUTE SEMAINE 4 & CONCLUSION
    # =========================================================================
    s8 = prs.slides.add_slide(blank_layout)
    bg8 = s8.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg8.fill.solid()
    bg8.fill.fore_color.rgb = DARK_BG
    bg8.line.fill.background()

    t_box8 = s8.shapes.add_textbox(Inches(0.8), Inches(0.55), Inches(11.5), Inches(1.0))
    tf8 = t_box8.text_frame
    p_tag8 = tf8.paragraphs[0]
    p_tag8.text = "PERSPECTIVES & TRANSITION".upper()
    p_tag8.font.size = Pt(9.5)
    p_tag8.font.bold = True
    p_tag8.font.color.rgb = ACCENT_AMBER
    p_t8 = tf8.add_paragraph()
    p_t8.text = "Feuille de Route : Transition vers le Développement Flutter"
    p_t8.font.size = Pt(22)
    p_t8.font.bold = True
    p_t8.font.color.rgb = WHITE

    steps = [
        ("Semaine 4", "Frontend & Thème Flutter", [
            "Architecture modulaire Flutter",
            "Implémentation Material Design 3",
            "Écran Auth SMS (Firebase OTP)",
            "Grille de découverte des métiers"
        ], ACCENT_BLUE),

        ("Semaine 5", "Profils & Intents Natifs", [
            "Fiches profils complètes des artisans",
            "Intégration Appel direct & WhatsApp",
            "Synchronisation Cloud Firestore",
            "Interrupteur temps réel de disponibilité"
        ], ACCENT_AMBER),

        ("Semaines 6-7", "Avis & Tests Utilisateurs", [
            "Système de notation post-contact",
            "Canal de signalement de litiges",
            "Tests fonctionnels sur Android",
            "Retours utilisateurs avec artisans"
        ], ACCENT_GREEN)
    ]

    for s_idx, (week_tag, step_title, step_points, step_color) in enumerate(steps):
        s_card = s8.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + s_idx*3.95), Inches(1.85), Inches(3.75), Inches(3.45))
        s_card.fill.solid()
        s_card.fill.fore_color.rgb = DARK_CARD
        s_card.line.color.rgb = DARK_BORDER
        s_card.line.width = Pt(1.5)
        
        c_bar = s8.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8 + s_idx*3.95), Inches(1.85), Inches(3.75), Inches(0.1))
        c_bar.fill.solid()
        c_bar.fill.fore_color.rgb = step_color
        c_bar.line.fill.background()

        tf_sc = s_card.text_frame
        tf_sc.margin_left = tf_sc.margin_right = tf_sc.margin_top = Inches(0.25)
        p_w = tf_sc.paragraphs[0]
        p_w.text = week_tag.upper()
        p_w.font.size = Pt(8.5)
        p_w.font.bold = True
        p_w.font.color.rgb = step_color
        
        p_st = tf_sc.add_paragraph()
        p_st.text = step_title
        p_st.font.size = Pt(13)
        p_st.font.bold = True
        p_st.font.color.rgb = WHITE
        p_st.space_after = Pt(14)

        for pt in step_points:
            p_pt = tf_sc.add_paragraph()
            p_pt.text = f"•  {pt}"
            p_pt.font.size = Pt(9.5)
            p_pt.font.color.rgb = RGBColor(203, 213, 225)
            p_pt.space_after = Pt(6)

    qa_card = s8.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(5.6), Inches(11.733), Inches(1.2))
    qa_card.fill.solid()
    qa_card.fill.fore_color.rgb = RGBColor(15, 23, 42)
    qa_card.line.color.rgb = ACCENT_BLUE
    qa_card.line.width = Pt(1.5)
    tf_qa = qa_card.text_frame
    tf_qa.vertical_anchor = MSO_ANCHOR.MIDDLE
    p_q1 = tf_qa.paragraphs[0]
    p_q1.text = "Merci pour votre attention !"
    p_q1.font.size = Pt(15)
    p_q1.font.bold = True
    p_q1.font.color.rgb = WHITE
    p_q1.alignment = PP_ALIGN.CENTER
    p_q2 = tf_qa.add_paragraph()
    p_q2.text = "Session d'Échanges & Questions — Dr. Maroua Nouioua"
    p_q2.font.size = Pt(11)
    p_q2.font.color.rgb = RGBColor(147, 197, 253)
    p_q2.alignment = PP_ALIGN.CENTER

    output_path = "ServiGo_Presentation_Semaine3.pptx"
    try:
        prs.save(output_path)
        print(f"Presentation saved successfully as '{output_path}'")
    except PermissionError:
        output_alt = "ServiGo_Presentation_Semaine3_v3.pptx"
        prs.save(output_alt)
        print(f"File locked by PowerPoint. Saved as '{output_alt}'")

if __name__ == "__main__":
    build_v3_presentation()
