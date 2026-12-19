extends Node3D

var joueur: Node3D
var camera: Camera3D
var vitesse = 5.0
var argent_joueur = 0
var carburant = 100.0
var label_carburant: Label
var bouton_carburant: Button
var tableau_bord: Label
var niveau_chauffeur = 1
var courses_terminees = 0
var points_chauffeur = 0
var vehicules_possedes = ["Velo"]
var vehicule_actuel = "Velo"
var garage_panel: Panel
var garage_label: Label
var missions = [
    {"nom": "Hamdallaye", "depart": Vector3(4.5, 0, -8), "destination": Vector3(-4.5, 0, -25), "prix": 750},
    {"nom": "ACI 2000", "depart": Vector3(-4.5, 0, -38), "destination": Vector3(4.5, 0, -55), "prix": 1200},
    {"nom": "Badalabougou", "depart": Vector3(4.5, 0, -68), "destination": Vector3(0, 0, -90), "prix": 2000},
    {"nom": "Banconi", "depart": Vector3(-4.5, 0, -78), "destination": Vector3(4.5, 0, -92), "prix": 1500},
    {"nom": "Koulouba", "depart": Vector3(4.5, 0, 12), "destination": Vector3(-4.5, 0, 28), "prix": 1800},
    {"nom": "Faladie", "depart": Vector3(-4.5, 0, 42), "destination": Vector3(4.5, 0, 60), "prix": 2200},
    {"nom": "Kati", "depart": Vector3(4.5, 0, 75), "destination": Vector3(-4.5, 0, 92), "prix": 3000},
    {"nom": "Sogoniko", "depart": Vector3(-4.5, 0, 5), "destination": Vector3(4.5, 0, 35), "prix": 1700},
    {"nom": "Magnambougou", "depart": Vector3(4.5, 0, -42), "destination": Vector3(-4.5, 0, -72), "prix": 2300},
    {"nom": "Lafiabougou", "depart": Vector3(-4.5, 0, 65), "destination": Vector3(4.5, 0, 88), "prix": 1900},
    {"nom": "Medina Coura", "depart": Vector3(4.5, 0, -18), "destination": Vector3(-4.5, 0, -48), "prix": 2100},
    {"nom": "Niamakoro", "depart": Vector3(-4.5, 0, -12), "destination": Vector3(4.5, 0, 18), "prix": 2500}
]
var clients_visuels = []
var mission_actuelle = 0
var etat_mission = "attente"
var interface_mission: Label
var bouton_mission: Button
var marqueur_destination: MeshInstance3D
var gps_panel: Panel
var gps_dessin: Control
var gps_quartier: Label
var commandes = {"gauche": false, "droite": false, "avant": false, "arriere": false}

func _ready():
    creer_environnement()
    creer_route()
    creer_lampadaires_bamako()
    creer_quartier_bamako()
    creer_marche_bamako()
    creer_station_service_bamako()
    creer_garage_bamako()
    creer_velo_et_chauffeur()
    creer_camera()
    creer_lumiere()
    creer_commandes_tactiles()
    creer_clients_missions()
    creer_interface_missions()
    creer_mini_gps()
    creer_circulation_bamako()
    print("GVMS DRIVER 3D : COMMANDES TACTILES AJOUTEES")

func creer_environnement():
    var monde = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.48, 0.72, 0.88)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.8, 0.8, 0.8)
    env.ambient_light_energy = 0.7
    monde.environment = env
    add_child(monde)

    creer_bloc("Terrain", Vector3(200, 0.3, 200),
        Vector3(0, -0.2, 0), Color(0.32, 0.48, 0.25))


func creer_lampadaires_bamako():
    for i in range(8):
        var z = -25.0 + i * 10.0
        for cote in [-1.0, 1.0]:
            var x = cote * 8.0
            creer_bloc("Pied lampadaire", Vector3(0.7, 0.3, 0.7), Vector3(x, 0.15, z), Color(0.18, 0.18, 0.2))
            creer_bloc("Poteau lampadaire", Vector3(0.18, 5.0, 0.18), Vector3(x, 2.7, z), Color(0.12, 0.12, 0.14))
            creer_bloc("Bras lampadaire", Vector3(1.4, 0.15, 0.18), Vector3(x - cote * 0.6, 5.1, z), Color(0.12, 0.12, 0.14))
            creer_bloc("Lampe lampadaire", Vector3(0.7, 0.2, 0.45), Vector3(x - cote * 1.2, 5.0, z), Color(1.0, 0.9, 0.55))
    print("LAMPADAIRES DE BAMAKO : 16 INSTALLATIONS AJOUTEES.")

func creer_route():
    creer_bloc("Route principale", Vector3(12, 0.2, 200),
        Vector3(0, 0, 0), Color(0.16, 0.16, 0.17))

    for z in range(-90, 100, 10):
        creer_bloc("Marquage", Vector3(0.16, 0.035, 4),
            Vector3(0, 0.12, z), Color.WHITE)

func creer_bloc(nom, taille, position, couleur):
    var objet = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = taille
    objet.mesh = mesh
    objet.name = nom
    objet.position = position
    objet.material_override = materiau(couleur)
    add_child(objet)

func materiau(couleur):
    var mat = StandardMaterial3D.new()
    mat.albedo_color = couleur
    return mat

func creer_velo_et_chauffeur():
    joueur = Node3D.new()
    joueur.name = "CHAUFFEUR_ET_VELO"
    add_child(joueur)

    # Les deux roues
    creer_roue(Vector3(0, 0.52, 1.0), "Roue arrière")
    creer_roue(Vector3(0, 0.52, -1.0), "Roue avant")

    var noir = Color(0.035, 0.035, 0.035)
    var metal = Color(0.65, 0.68, 0.7)
    var rouge = Color(0.8, 0.08, 0.04)

    # Cadre du vélo
    creer_barre(Vector3(0, 0.52, 1.0), Vector3(0, 1.05, 0.3), rouge, 0.045)
    creer_barre(Vector3(0, 1.05, 0.3), Vector3(0, 0.62, 0.1), rouge, 0.045)
    creer_barre(Vector3(0, 0.62, 0.1), Vector3(0, 0.52, 1.0), rouge, 0.045)
    creer_barre(Vector3(0, 0.52, 1.0), Vector3(0, 1.15, -0.65), metal, 0.04)
    creer_barre(Vector3(0, 1.15, -0.65), Vector3(0, 0.52, -1.0), metal, 0.04)
    creer_barre(Vector3(0, 0.62, 0.1), Vector3(0, 1.15, -0.65), rouge, 0.045)

    # Selle
    creer_bloc_joueur("Selle", Vector3(0.35, 0.09, 0.28),
        Vector3(0, 1.12, 0.3), noir)

    # Guidon
    creer_barre(Vector3(-0.4, 1.28, -0.68),
        Vector3(0.4, 1.28, -0.68), metal, 0.055)

    # Pédalier
    creer_boule(Vector3(0, 0.62, 0.1), 0.13, metal)

    # Chauffeur : corps
    creer_capsule(Vector3(0, 1.72, 0.35), 0.22, 0.72,
        Color(0.12, 0.25, 0.8))

    # Tête
    creer_boule(Vector3(0, 2.3, 0.2), 0.23,
        Color(0.65, 0.4, 0.25))

    # Bras vers le guidon
    creer_barre(Vector3(-0.17, 1.95, 0.25),
        Vector3(-0.3, 1.28, -0.62), Color(0.65, 0.4, 0.25), 0.09)
    creer_barre(Vector3(0.17, 1.95, 0.25),
        Vector3(0.3, 1.28, -0.62), Color(0.65, 0.4, 0.25), 0.09)

    # Jambes
    creer_barre(Vector3(-0.12, 1.48, 0.4),
        Vector3(-0.16, 0.68, 0.1), Color(0.08, 0.08, 0.1), 0.11)
    creer_barre(Vector3(0.12, 1.48, 0.4),
        Vector3(0.16, 0.68, 0.1), Color(0.08, 0.08, 0.1), 0.11)

func creer_roue(position, nom):
    var roue = MeshInstance3D.new()
    var mesh = CylinderMesh.new()
    mesh.top_radius = 0.5
    mesh.bottom_radius = 0.5
    mesh.height = 0.12
    mesh.radial_segments = 32
    roue.mesh = mesh
    roue.name = nom
    roue.position = position
    roue.rotation_degrees.z = 90
    roue.material_override = materiau(Color(0.025, 0.025, 0.025))
    joueur.add_child(roue)

    # Jante
    var jante = MeshInstance3D.new()
    var jante_mesh = TorusMesh.new()
    jante_mesh.inner_radius = 0.43
    jante_mesh.outer_radius = 0.46
    jante.mesh = jante_mesh
    jante.position = position
    jante.rotation_degrees.y = 90
    jante.material_override = materiau(Color(0.7, 0.7, 0.72))
    joueur.add_child(jante)

    creer_boule(position, 0.09, Color(0.7, 0.7, 0.7))

func creer_barre(debut, fin, couleur, epaisseur):
    var milieu = (debut + fin) / 2.0
    var direction = fin - debut
    var barre = MeshInstance3D.new()
    var mesh = CylinderMesh.new()
    mesh.top_radius = epaisseur
    mesh.bottom_radius = epaisseur
    mesh.height = direction.length()
    barre.mesh = mesh
    barre.position = milieu
    barre.quaternion = Quaternion(Vector3.UP, direction.normalized())
    barre.material_override = materiau(couleur)
    joueur.add_child(barre)

func creer_boule(position, rayon, couleur):
    var objet = MeshInstance3D.new()
    var mesh = SphereMesh.new()
    mesh.radius = rayon
    mesh.height = rayon * 2.0
    objet.mesh = mesh
    objet.position = position
    objet.material_override = materiau(couleur)
    joueur.add_child(objet)

func creer_capsule(position, rayon, hauteur, couleur):
    var objet = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    mesh.radius = rayon
    mesh.height = hauteur
    objet.mesh = mesh
    objet.position = position
    objet.material_override = materiau(couleur)
    joueur.add_child(objet)

func creer_bloc_joueur(nom, taille, position, couleur):
    var objet = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = taille
    objet.mesh = mesh
    objet.name = nom
    objet.position = position
    objet.material_override = materiau(couleur)
    joueur.add_child(objet)

func creer_camera():
    camera = Camera3D.new()
    camera.position = Vector3(0, 5, 9)
    camera.current = true
    add_child(camera)
    camera.look_at(Vector3(0, 1, 0))

func creer_lumiere():
    var soleil = DirectionalLight3D.new()
    soleil.rotation_degrees = Vector3(-50, -30, 0)
    soleil.shadow_enabled = true
    add_child(soleil)


func creer_commandes_tactiles():
    var couche = CanvasLayer.new()
    couche.name = "COMMANDES_ANDROID"
    add_child(couche)

    var interface = Control.new()
    interface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    couche.add_child(interface)

    creer_bouton(interface, "▲", "avant", -190, -290)
    creer_bouton(interface, "◀", "gauche", -290, -190)
    creer_bouton(interface, "▼", "arriere", -190, -190)
    creer_bouton(interface, "▶", "droite", -90, -190)

func creer_bouton(parent, symbole, action, x, y):
    var bouton = Button.new()
    bouton.text = symbole
    bouton.position = Vector2(x, y)
    bouton.size = Vector2(88, 88)
    bouton.add_theme_font_size_override("font_size", 34)
    bouton.add_theme_color_override("font_color", Color.WHITE)
    bouton.modulate = Color(0.8, 0.85, 1.0, 0.9)
    parent.add_child(bouton)

    bouton.button_down.connect(func():
        commandes[action] = true
    )

    bouton.button_up.connect(func():
        commandes[action] = false
    )

func _process(delta):
    if joueur == null:
        return

    actualiser_mission()
    actualiser_gps()
    if bouton_carburant != null:
        var distance_station = joueur.global_position.distance_to(Vector3(17, 0, -58))
        bouton_carburant.visible = distance_station < 10.0 and carburant < 100.0
    actualiser_circulation(delta)

    var direction = Input.get_vector(
        "ui_left", "ui_right", "ui_up", "ui_down"
    )

    direction.x += float(commandes["droite"]) - float(commandes["gauche"])
    direction.y += float(commandes["arriere"]) - float(commandes["avant"])

    if direction.length() > 1.0:
        direction = direction.normalized()

    if direction.length() > 0.05 and carburant > 0.0:
        joueur.position.x += direction.x * vitesse * delta
        joueur.position.z += direction.y * vitesse * delta
        joueur.rotation.y = atan2(direction.x, -direction.y)
        carburant = max(0.0, carburant - delta * 0.35)

    if label_carburant != null:
        label_carburant.text = "CARBURANT : " + str(int(carburant)) + " %"

    var cible = joueur.global_position + Vector3(0, 5, 9)
    camera.global_position = camera.global_position.lerp(cible, delta * 3)
    camera.look_at(joueur.global_position + Vector3(0, 1, 0))


# VILLE INSPIREE DE BAMAKO, MALI

func creer_quartier_bamako():
    # Trottoirs
    creer_bloc("Trottoir gauche", Vector3(3, 0.25, 200),
        Vector3(-7.5, 0, 0), Color(0.65, 0.59, 0.48))
    creer_bloc("Trottoir droite", Vector3(3, 0.25, 200),
        Vector3(7.5, 0, 0), Color(0.65, 0.59, 0.48))

    # Boutiques et maisons de Bamako
    creer_batiment_bamako(-1, -20, "BOUTIQUE SYLLA",
        Color(0.78, 0.55, 0.32))
    creer_batiment_bamako(1, -35, "GVMS MARKET",
        Color(0.85, 0.72, 0.48))
    creer_batiment_bamako(-1, 5, "ALIMENTATION",
        Color(0.72, 0.43, 0.29))
    creer_batiment_bamako(1, 15, "BOUTIQUE",
        Color(0.85, 0.66, 0.42))
    creer_batiment_bamako(-1, 35, "MARCHE DE BAMAKO",
        Color(0.75, 0.57, 0.38))
    creer_batiment_bamako(1, 48, "QUARTIER DE BAMAKO",
        Color(0.82, 0.68, 0.49))

    # Arbres le long des rues
    for z in [-42, -5, 28, 60]:
        creer_arbre_bamako(-9, z)
        creer_arbre_bamako(9, z)

    print("QUARTIER INSPIRE DE BAMAKO CREE.")


func creer_marche_bamako():
    var couleurs = [
        Color(0.85, 0.15, 0.12),
        Color(0.95, 0.72, 0.12),
        Color(0.12, 0.55, 0.25),
        Color(0.15, 0.35, 0.8)
    ]

    for i in range(4):
        var z = 32 + i * 5
        var x = -10.0 if i % 2 == 0 else 10.0
        var couleur = couleurs[i]

        # Table du vendeur
        creer_bloc("Table du marche", Vector3(2.5, 0.9, 1.5),
            Vector3(x, 0.45, z), Color(0.38, 0.20, 0.09))

        # Marchandises
        creer_bloc("Marchandises", Vector3(1.8, 0.45, 1.0),
            Vector3(x, 1.1, z), Color(0.9, 0.55, 0.12))

        # Pieds du parasol
        creer_bloc("Poteau parasol", Vector3(0.12, 2.4, 0.12),
            Vector3(x, 1.2, z), Color(0.25, 0.18, 0.1))

        # Toit coloré du parasol
        creer_bloc("Parasol du marche", Vector3(3.2, 0.15, 2.5),
            Vector3(x, 2.5, z), couleur)

    print("MARCHE DE BAMAKO : 4 ETALS AJOUTES.")



func creer_station_service_bamako():
    # Sol de la station
    creer_bloc("Sol station-service", Vector3(13, 0.2, 17),
        Vector3(17, 0.12, -58), Color(0.35, 0.35, 0.32))

    # Auvent
    creer_bloc("Toit station-service", Vector3(12, 0.45, 14),
        Vector3(17, 5.2, -58), Color(0.85, 0.12, 0.08))

    # Piliers
    for x in [12.0, 22.0]:
        for z in [-64.0, -52.0]:
            creer_bloc("Pilier station-service", Vector3(0.45, 5.0, 0.45),
                Vector3(x, 2.7, z), Color(0.85, 0.82, 0.72))

    # Trois pompes
    for i in range(3):
        var x = 13.5 + i * 3.5
        creer_bloc("Base pompe carburant", Vector3(1.2, 0.25, 1.2),
            Vector3(x, 0.35, -58), Color(0.12, 0.12, 0.12))
        creer_bloc("Pompe carburant", Vector3(0.85, 1.8, 0.65),
            Vector3(x, 1.35, -58), Color(0.9, 0.9, 0.85))
        creer_bloc("Ecran pompe", Vector3(0.55, 0.35, 0.08),
            Vector3(x, 1.75, -57.65), Color(0.08, 0.12, 0.16))
        creer_bloc("Tuyau pompe", Vector3(0.12, 0.9, 0.12),
            Vector3(x + 0.48, 1.1, -58), Color(0.08, 0.08, 0.08))

    # Enseigne GVMS STATION
    var panneau = Label3D.new()
    panneau.text = "GVMS STATION"
    panneau.font_size = 64
    panneau.pixel_size = 0.015
    panneau.modulate = Color(1.0, 0.85, 0.2)
    panneau.position = Vector3(10.8, 5.8, -58)
    panneau.rotation_degrees.y = 90
    add_child(panneau)

    print("GVMS STATION : 3 POMPES ET UN AUVENT AJOUTES.")


func creer_garage_bamako():
    # Terrain du garage
    creer_bloc("Sol GVMS Garage", Vector3(13, 0.2, 16),
        Vector3(-17, 0.12, -58), Color(0.38, 0.38, 0.36))

    # Batiment principal
    creer_bloc("Batiment GVMS Garage", Vector3(12, 5, 10),
        Vector3(-17, 2.6, -64), Color(0.68, 0.68, 0.64))

    # Toit
    creer_bloc("Toit GVMS Garage", Vector3(12.5, 0.35, 10.5),
        Vector3(-17, 5.25, -64), Color(0.18, 0.2, 0.23))

    # Grande porte de garage
    creer_bloc("Porte atelier", Vector3(0.2, 3.5, 5),
        Vector3(-10.85, 1.9, -64), Color(0.12, 0.16, 0.2))

    # Deux postes de réparation
    for z in [-61.0, -67.0]:
        creer_bloc("Plateforme mecanique", Vector3(3.5, 0.25, 2.5),
            Vector3(-17, 0.35, z), Color(0.12, 0.12, 0.14))
        creer_bloc("Pied elevateur gauche", Vector3(0.25, 1.5, 0.25),
            Vector3(-18.2, 1.1, z), Color(0.9, 0.55, 0.08))
        creer_bloc("Pied elevateur droit", Vector3(0.25, 1.5, 0.25),
            Vector3(-15.8, 1.1, z), Color(0.9, 0.55, 0.08))

    # Enseigne
    var panneau = Label3D.new()
    panneau.text = "GVMS GARAGE"
    panneau.font_size = 64
    panneau.pixel_size = 0.015
    panneau.modulate = Color(1, 0.85, 0.2)
    panneau.position = Vector3(-10.7, 4.5, -64)
    panneau.rotation_degrees.y = -90
    add_child(panneau)

    print("GVMS GARAGE : ATELIER ET 2 POSTES AJOUTES.")

func creer_batiment_bamako(cote, z, enseigne, couleur):
    var x = cote * 11.0

    creer_bloc("Maison malienne",
        Vector3(6, 4, 8),
        Vector3(x, 2, z), couleur)

    # Toit plat
    creer_bloc("Toit plat",
        Vector3(6.3, 0.25, 8.3),
        Vector3(x, 4.12, z), Color(0.55, 0.38, 0.25))

    # Porte
    creer_bloc("Porte boutique",
        Vector3(0.15, 2, 1.2),
        Vector3(cote * 7.94, 1.1, z), Color(0.3, 0.16, 0.08))

    # Enseigne visible depuis la route
    var panneau = Label3D.new()
    panneau.text = enseigne
    panneau.font_size = 48
    panneau.pixel_size = 0.012
    panneau.modulate = Color(1, 0.9, 0.25)
    panneau.position = Vector3(cote * 7.85, 3.2, z)
    panneau.rotation_degrees.y = 90 if cote > 0 else -90
    add_child(panneau)

func creer_arbre_bamako(x, z):
    var tronc = MeshInstance3D.new()
    var cylindre = CylinderMesh.new()
    cylindre.top_radius = 0.12
    cylindre.bottom_radius = 0.2
    cylindre.height = 2.5
    tronc.mesh = cylindre
    tronc.position = Vector3(x, 1.25, z)
    tronc.material_override = materiau(Color(0.35, 0.19, 0.08))
    add_child(tronc)

    var feuillage = MeshInstance3D.new()
    var boule = SphereMesh.new()
    boule.radius = 1.1
    boule.height = 2.0
    feuillage.mesh = boule
    feuillage.position = Vector3(x, 2.8, z)
    feuillage.material_override = materiau(Color(0.18, 0.38, 0.12))
    add_child(feuillage)


# CLIENTS ET MISSIONS DE TRANSPORT

func creer_clients_missions():
    for i in range(missions.size()):
        var client = Node3D.new()
        client.name = "CLIENT_" + str(i + 1)
        client.position = missions[i]["depart"]
        client.visible = (i == 0)
        add_child(client)
        clients_visuels.append(client)

        var corps = MeshInstance3D.new()
        var capsule = CapsuleMesh.new()
        capsule.radius = 0.22
        capsule.height = 0.9
        corps.mesh = capsule
        corps.position.y = 0.75
        corps.material_override = materiau(Color(0.15, 0.35, 0.8))
        client.add_child(corps)

        var tete = MeshInstance3D.new()
        var sphere = SphereMesh.new()
        sphere.radius = 0.19
        sphere.height = 0.38
        tete.mesh = sphere
        tete.position.y = 1.35
        tete.material_override = materiau(Color(0.65, 0.4, 0.25))
        client.add_child(tete)

        var nom = Label3D.new()
        nom.text = "CLIENT"
        nom.position.y = 1.8
        nom.font_size = 48
        nom.pixel_size = 0.012
        nom.modulate = Color.YELLOW
        client.add_child(nom)

    print("3 CLIENTS DE BAMAKO AJOUTES.")


func creer_mini_gps():
    gps_panel = Panel.new()
    gps_panel.name = "MINI_CARTE_GPS"
    gps_panel.position = Vector2(900, 20)
    gps_panel.size = Vector2(340, 260)

    var style = StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.08, 0.12, 0.92)
    style.border_color = Color(0.2, 0.8, 0.7)
    style.set_border_width_all(3)
    style.set_corner_radius_all(14)
    gps_panel.add_theme_stylebox_override("panel", style)

    add_child(gps_panel)

    gps_quartier = Label.new()
    gps_quartier.position = Vector2(12, 8)
    gps_quartier.size = Vector2(310, 35)
    gps_quartier.text = "GPS - BAMAKO"
    gps_quartier.add_theme_font_size_override("font_size", 20)
    gps_quartier.add_theme_color_override("font_color", Color.WHITE)
    gps_panel.add_child(gps_quartier)

    gps_dessin = Control.new()
    gps_dessin.position = Vector2(12, 48)
    gps_dessin.size = Vector2(310, 195)
    gps_dessin.draw.connect(_dessiner_mini_gps)
    gps_panel.add_child(gps_dessin)


func _dessiner_mini_gps():
    if gps_dessin == null or joueur == null:
        return

    var taille = gps_dessin.size
    var centre = taille / 2.0

    gps_dessin.draw_rect(Rect2(Vector2.ZERO, taille), Color(0.12, 0.19, 0.16))
    gps_dessin.draw_line(Vector2(centre.x, 0), Vector2(centre.x, taille.y), Color(0.75, 0.72, 0.58), 18)
    gps_dessin.draw_line(Vector2(0, centre.y), Vector2(taille.x, centre.y), Color(0.75, 0.72, 0.58), 18)

    var mission = missions[mission_actuelle]
    var cible = mission["depart"] if etat_mission == "attente" else mission["destination"]
    var ecart = cible - joueur.global_position

    var joueur_point = centre
    var point_cible = centre + Vector2(ecart.x, ecart.z) * 3.0
    point_cible.x = clamp(point_cible.x, 8.0, taille.x - 8.0)
    point_cible.y = clamp(point_cible.y, 8.0, taille.y - 8.0)

    gps_dessin.draw_line(joueur_point, point_cible, Color(0.1, 0.9, 0.5), 3)
    gps_dessin.draw_circle(point_cible, 7, Color.YELLOW if etat_mission == "attente" else Color.LIME_GREEN)
    gps_dessin.draw_circle(joueur_point, 8, Color(0.15, 0.55, 1.0))

    if ecart.length() > 0.1:
        var direction = Vector2(ecart.x, ecart.z).normalized()
        var fleche = joueur_point + direction * 22.0
        gps_dessin.draw_line(joueur_point, fleche, Color.WHITE, 4)
        gps_dessin.draw_circle(fleche, 4, Color.WHITE)


func actualiser_gps():
    if gps_quartier == null or gps_dessin == null:
        return

    var mission = missions[mission_actuelle]
    var cible = mission["depart"] if etat_mission == "attente" else mission["destination"]
    var distance = joueur.global_position.distance_to(cible)

    var statut = "CLIENT A RECUPERER" if etat_mission == "attente" else "DESTINATION"
    gps_quartier.text = "GPS - " + mission["nom"] + "
" + statut + " : " + str(int(distance)) + " m"
    gps_dessin.queue_redraw()

func creer_interface_missions():
    var couche = CanvasLayer.new()
    couche.name = "INTERFACE_MISSIONS"
    add_child(couche)

    interface_mission = Label.new()
    interface_mission.position = Vector2(20, 20)
    interface_mission.size = Vector2(650, 110)
    interface_mission.add_theme_font_size_override("font_size", 24)
    interface_mission.add_theme_color_override("font_color", Color.WHITE)
    couche.add_child(interface_mission)

    tableau_bord = Label.new()
    tableau_bord.position = Vector2(20, 245)
    tableau_bord.size = Vector2(650, 125)
    tableau_bord.add_theme_font_size_override("font_size", 22)
    tableau_bord.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
    couche.add_child(tableau_bord)

    label_carburant = Label.new()
    label_carburant.text = "CARBURANT : 100 %"
    label_carburant.position = Vector2(850, 20)
    label_carburant.size = Vector2(400, 50)
    label_carburant.add_theme_font_size_override("font_size", 26)
    label_carburant.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
    couche.add_child(label_carburant)

    bouton_carburant = Button.new()
    bouton_carburant.text = "FAIRE LE PLEIN : 1 000 FCFA"
    bouton_carburant.position = Vector2(850, 75)
    bouton_carburant.size = Vector2(350, 65)
    bouton_carburant.add_theme_font_size_override("font_size", 20)
    bouton_carburant.visible = false
    couche.add_child(bouton_carburant)
    bouton_carburant.pressed.connect(ravitailler_carburant)

    bouton_mission = Button.new()
    bouton_mission.text = "PRENDRE LE CLIENT"
    bouton_mission.position = Vector2(20, 145)
    bouton_mission.size = Vector2(300, 85)
    bouton_mission.add_theme_font_size_override("font_size", 23)
    bouton_mission.visible = false
    couche.add_child(bouton_mission)
    bouton_mission.pressed.connect(action_mission)

    marqueur_destination = MeshInstance3D.new()
    var cercle = CylinderMesh.new()
    cercle.top_radius = 1.0
    cercle.bottom_radius = 1.0
    cercle.height = 0.12
    marqueur_destination.mesh = cercle
    marqueur_destination.material_override = materiau(Color(0.1, 0.9, 0.2))
    marqueur_destination.visible = false
    add_child(marqueur_destination)

    actualiser_mission()


func ravitailler_carburant():
    if joueur == null:
        return

    var distance_station = joueur.global_position.distance_to(Vector3(17, 0, -58))
    if distance_station >= 10.0:
        return

    if argent_joueur < 1000:
        bouton_carburant.text = "ARGENT INSUFFISANT"
        return

    if carburant >= 100.0:
        bouton_carburant.text = "RESERVOIR DEJA PLEIN"
        return

    argent_joueur -= 1000
    carburant = min(100.0, carburant + 20.0)
    bouton_carburant.text = "FAIRE LE PLEIN : 1 000 FCFA"
    print("PLEIN EFFECTUE : ", int(carburant), "%")

func actualiser_mission():
    if interface_mission == null:
        return

    if tableau_bord != null:
        tableau_bord.text = "ARGENT : " + str(argent_joueur) + " FCFA | NIVEAU : " + str(niveau_chauffeur) + "\\nCOURSES : " + str(courses_terminees) + " | POINTS : " + str(points_chauffeur)

    var mission = missions[mission_actuelle]
    var nom = mission["nom"]
    var prix = mission["prix"]

    if etat_mission == "attente":
        var distance = joueur.global_position.distance_to(
            clients_visuels[mission_actuelle].global_position
        )
        interface_mission.text = "GVMS DRIVER 3D - BAMAKO\nQuartier : " + nom + "\nCourse : " + str(prix) + " FCFA\nChauffeur niveau " + str(niveau_chauffeur) + " | Courses : " + str(courses_terminees) + "\nDistance du client : " + str(int(distance)) + " m"
        bouton_mission.visible = distance < 3.5
        bouton_mission.text = "PRENDRE LE CLIENT"

    elif etat_mission == "transport":
        var distance = joueur.global_position.distance_to(mission["destination"])
        interface_mission.text = "CLIENT A BORD\nDestination : " + nom + "\nPaiement : " + str(prix) + " FCFA\nDistance restante : " + str(int(distance)) + " m\nNiveau chauffeur : " + str(niveau_chauffeur)
        bouton_mission.visible = distance < 3.5
        bouton_mission.text = "TERMINER LA COURSE"

func action_mission():
    var mission = missions[mission_actuelle]

    if etat_mission == "attente":
        var distance = joueur.global_position.distance_to(
            clients_visuels[mission_actuelle].global_position
        )
        if distance > 3.5:
            return

        clients_visuels[mission_actuelle].visible = false
        etat_mission = "transport"
        marqueur_destination.position = mission["destination"]
        marqueur_destination.visible = true
        print("CLIENT RECUPERE : ", mission["nom"])

    elif etat_mission == "transport":
        var distance = joueur.global_position.distance_to(mission["destination"])
        if distance > 3.5:
            return

        argent_joueur += mission["prix"]
        courses_terminees += 1
        points_chauffeur += 10
        marqueur_destination.visible = false

        if courses_terminees % 3 == 0:
            argent_joueur += 1000
            points_chauffeur += 20
            print("BONUS CHAUFFEUR : +1000 FCFA")

        niveau_chauffeur = 1 + int(courses_terminees / 3)

        print("COURSE TERMINEE : +", mission["prix"], " FCFA")
        print("ARGENT TOTAL : ", argent_joueur, " FCFA")
        print("NIVEAU CHAUFFEUR : ", niveau_chauffeur)

        actualiser_garage()

        mission_actuelle += 1
        if mission_actuelle >= missions.size():
            mission_actuelle = 0

        etat_mission = "attente"
        clients_visuels[mission_actuelle].visible = true

    actualiser_mission()


# CIRCULATION URBAINE INSPIREE DE BAMAKO

var circulation = []

func creer_circulation_bamako():
    # Voitures
    creer_vehicule_circulation(Vector3(-2.5, 0, -35), Color(0.85, 0.12, 0.06), 5.0, "voiture")
    creer_vehicule_circulation(Vector3(2.5, 0, -65), Color(0.9, 0.85, 0.1), 4.0, "voiture")
    creer_vehicule_circulation(Vector3(-2.5, 0, -95), Color(0.15, 0.25, 0.75), 6.0, "voiture")

    # Taxis jaunes de Bamako
    creer_vehicule_circulation(Vector3(2.5, 0, 25), Color(0.95, 0.72, 0.05), 5.5, "taxi")
    creer_vehicule_circulation(Vector3(-2.5, 0, 75), Color(0.95, 0.72, 0.05), 5.0, "taxi")

    # Sotrama verts et blancs
    creer_vehicule_circulation(Vector3(2.5, 0, -15), Color(0.12, 0.55, 0.22), 4.0, "sotrama")
    creer_vehicule_circulation(Vector3(-2.5, 0, 50), Color(0.12, 0.55, 0.22), 4.5, "sotrama")

    # Motos-taxis
    creer_vehicule_circulation(Vector3(-4.2, 0, -15), Color(0.95, 0.55, 0.05), 7.0, "moto")
    creer_vehicule_circulation(Vector3(4.2, 0, -50), Color(0.1, 0.65, 0.25), 8.0, "moto")
    creer_vehicule_circulation(Vector3(-4.2, 0, 55), Color(0.8, 0.1, 0.5), 6.0, "moto")

    # Circulation supplementaire de Bamako
    creer_vehicule_circulation(Vector3(-2.5, 0, 10), Color(0.15, 0.55, 0.85), 5.2, "voiture")
    creer_vehicule_circulation(Vector3(2.5, 0, 95), Color(0.35, 0.35, 0.35), 4.8, "voiture")

    # Taxis jaunes supplementaires
    creer_vehicule_circulation(Vector3(-2.5, 0, -5), Color(0.95, 0.72, 0.05), 5.8, "taxi")
    creer_vehicule_circulation(Vector3(2.5, 0, -85), Color(0.95, 0.72, 0.05), 5.2, "taxi")

    # Sotrama supplementaires
    creer_vehicule_circulation(Vector3(2.5, 0, 15), Color(0.12, 0.55, 0.22), 4.2, "sotrama")
    creer_vehicule_circulation(Vector3(-2.5, 0, -75), Color(0.12, 0.55, 0.22), 4.6, "sotrama")

    # Motos-taxis supplementaires
    creer_vehicule_circulation(Vector3(-4.2, 0, 90), Color(0.95, 0.55, 0.05), 7.5, "moto")
    creer_vehicule_circulation(Vector3(4.2, 0, 20), Color(0.1, 0.65, 0.25), 8.5, "moto")

    # Pietons
    creer_pieton_circulation(Vector3(-7.5, 0, -30), 1.2)
    creer_pieton_circulation(Vector3(7.5, 0, -5), -1.0)
    creer_pieton_circulation(Vector3(-7.5, 0, 25), 1.4)
    creer_pieton_circulation(Vector3(7.5, 0, 50), -1.3)
    creer_pieton_circulation(Vector3(-7.5, 0, -55), 1.1)
    creer_pieton_circulation(Vector3(7.5, 0, 80), -1.2)

    print("CIRCULATION DE BAMAKO : TAXIS, SOTRAMA, MOTOS ET PIETONS.")

func creer_vehicule_circulation(position, couleur, vitesse_vehicule, type):
    var vehicule = Node3D.new()
    vehicule.position = position
    vehicule.name = type.to_upper()
    add_child(vehicule)

    if type == "sotrama":
        # Carrosserie blanche et bande verte
        ajouter_mesh_local(vehicule, Vector3(0, 0.95, 0), Vector3(1.8, 1.45, 3.8), Color(0.92, 0.92, 0.86))
        ajouter_mesh_local(vehicule, Vector3(0, 0.48, 0), Vector3(1.84, 0.35, 3.82), couleur)
        ajouter_mesh_local(vehicule, Vector3(0, 1.72, 0), Vector3(1.65, 0.12, 3.3), Color(0.15, 0.15, 0.15))

        # Vitres
        ajouter_mesh_local(vehicule, Vector3(0, 1.25, -1.91), Vector3(1.35, 0.65, 0.035), Color(0.2, 0.42, 0.55))
        ajouter_mesh_local(vehicule, Vector3(0, 1.25, 1.91), Vector3(1.35, 0.65, 0.035), Color(0.2, 0.42, 0.55))

        for x in [-0.92, 0.92]:
            for z in [-1.25, 1.25]:
                ajouter_mesh_local(vehicule, Vector3(x, 0.4, z), Vector3(0.2, 0.58, 0.62), Color(0.035, 0.035, 0.035))

        # Inscription SOTRAMA
        var panneau = Label3D.new()
        panneau.text = "SOTRAMA"
        panneau.font_size = 48
        panneau.position = Vector3(0, 1.0, -1.94)
        panneau.rotation.y = PI
        panneau.modulate = Color(0.05, 0.45, 0.12)
        vehicule.add_child(panneau)

    elif type == "taxi":
        # Taxi jaune
        ajouter_mesh_local(vehicule, Vector3(0, 0.65, 0), Vector3(1.75, 0.7, 3.2), couleur)
        ajouter_mesh_local(vehicule, Vector3(0, 1.2, -0.15), Vector3(1.5, 0.65, 1.65), couleur)
        ajouter_mesh_local(vehicule, Vector3(0, 1.25, -1.0), Vector3(1.25, 0.42, 0.04), Color(0.2, 0.45, 0.6))
        ajouter_mesh_local(vehicule, Vector3(0, 1.25, 0.68), Vector3(1.25, 0.42, 0.04), Color(0.2, 0.45, 0.6))

        for x in [-0.88, 0.88]:
            for z in [-1.0, 1.0]:
                ajouter_mesh_local(vehicule, Vector3(x, 0.35, z), Vector3(0.2, 0.52, 0.52), Color(0.025, 0.025, 0.025))

        var panneau_taxi = Label3D.new()
        panneau_taxi.text = "TAXI"
        panneau_taxi.font_size = 48
        panneau_taxi.position = Vector3(0, 1.7, -0.2)
        panneau_taxi.modulate = Color(0.08, 0.08, 0.08)
        vehicule.add_child(panneau_taxi)

    elif type == "voiture":
        ajouter_mesh_local(vehicule, Vector3(0, 0.65, 0), Vector3(1.65, 0.7, 3.0), couleur)
        ajouter_mesh_local(vehicule, Vector3(0, 1.15, 0.1), Vector3(1.35, 0.65, 1.55), Color(0.15, 0.22, 0.3))

        for x in [-0.85, 0.85]:
            for z in [-0.95, 0.95]:
                ajouter_mesh_local(vehicule, Vector3(x, 0.35, z), Vector3(0.22, 0.55, 0.55), Color(0.04, 0.04, 0.04))

    else:
        # Moto et conducteur
        ajouter_mesh_local(vehicule, Vector3(0, 0.75, 0), Vector3(0.45, 0.65, 1.4), couleur)
        ajouter_mesh_local(vehicule, Vector3(0, 1.35, 0), Vector3(0.45, 0.65, 0.45), Color(0.12, 0.12, 0.12))

        for z in [-0.65, 0.65]:
            var roue = MeshInstance3D.new()
            var mesh = CylinderMesh.new()
            mesh.top_radius = 0.32
            mesh.bottom_radius = 0.32
            mesh.height = 0.15
            roue.mesh = mesh
            roue.position = Vector3(0, 0.35, z)
            roue.rotation_degrees.z = 90
            roue.material_override = materiau(Color(0.025, 0.025, 0.025))
            vehicule.add_child(roue)

    circulation.append({
        "node": vehicule,
        "vitesse": vitesse_vehicule,
        "type": type,
        "direction": 1.0 if position.z < 0 else -1.0
    })

func creer_pieton_circulation(position, vitesse_pieton):
    var pieton = Node3D.new()
    pieton.position = position
    add_child(pieton)

    ajouter_mesh_local(pieton, Vector3(0, 0.8, 0), Vector3(0.45, 0.9, 0.35), Color(0.12, 0.35, 0.75))

    var tete = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.2
    sphere.height = 0.4
    tete.mesh = sphere
    tete.position = Vector3(0, 1.4, 0)
    tete.material_override = materiau(Color(0.65, 0.4, 0.25))
    pieton.add_child(tete)

    circulation.append({
        "node": pieton,
        "vitesse": abs(vitesse_pieton),
        "type": "pieton",
        "direction": sign(vitesse_pieton)
    })

func ajouter_mesh_local(parent, position, taille, couleur):
    var objet = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = taille
    objet.mesh = mesh
    objet.position = position
    objet.material_override = materiau(couleur)
    parent.add_child(objet)

func actualiser_circulation(delta):
    for element in circulation:
        var objet = element["node"]
        if not is_instance_valid(objet):
            continue

        objet.position.z += element["vitesse"] * element["direction"] * delta

        if objet.position.z > 105:
            objet.position.z = -105
        elif objet.position.z < -105:
            objet.position.z = 105


# GARAGE ET ACHAT DE VEHICULES

func creer_garage():
    var couche = CanvasLayer.new()
    couche.name = "GARAGE_GVMS"
    add_child(couche)

    var bouton = Button.new()
    bouton.text = "GARAGE"
    bouton.position = Vector2(20, 250)
    bouton.size = Vector2(220, 75)
    bouton.add_theme_font_size_override("font_size", 25)
    couche.add_child(bouton)

    garage_panel = Panel.new()
    garage_panel.position = Vector2(30, 100)
    garage_panel.size = Vector2(550, 460)
    garage_panel.visible = false
    couche.add_child(garage_panel)

    garage_label = Label.new()
    garage_label.position = Vector2(20, 15)
    garage_label.size = Vector2(500, 65)
    garage_label.add_theme_font_size_override("font_size", 24)
    garage_panel.add_child(garage_label)

    creer_bouton_garage("FERMER", 350, 15, fermer_garage)
    creer_bouton_garage("ACHETER MOTO - 15 000 F", 20, 100, acheter_moto)
    creer_bouton_garage("ACHETER TAXI - 150 000 F", 20, 190, acheter_taxi)
    creer_bouton_garage("CHOISIR VELO", 20, 280, choisir_velo)

    actualiser_garage()
    bouton.pressed.connect(ouvrir_garage)

func creer_bouton_garage(texte, x, y, action):
    var bouton = Button.new()
    bouton.text = texte
    bouton.position = Vector2(x, y)
    bouton.size = Vector2(480, 65)
    bouton.add_theme_font_size_override("font_size", 21)
    garage_panel.add_child(bouton)
    bouton.pressed.connect(action)

func ouvrir_garage():
    garage_panel.visible = true
    actualiser_garage()

func fermer_garage():
    garage_panel.visible = false

func actualiser_garage():
    garage_label.text = "GARAGE GVMS\nArgent : " + str(argent_joueur) + " FCFA\nVehicule actuel : " + vehicule_actuel + "\nVehicules : " + ", ".join(vehicules_possedes)

func acheter_moto():
    if "Moto" in vehicules_possedes:
        vehicule_actuel = "Moto"
    elif argent_joueur >= 15000:
        argent_joueur -= 15000
        vehicules_possedes.append("Moto")
        vehicule_actuel = "Moto"
        print("MOTO ACHETEE !")
    else:
        print("ARGENT INSUFFISANT POUR LA MOTO.")

    actualiser_garage()

func acheter_taxi():
    if "Taxi" in vehicules_possedes:
        vehicule_actuel = "Taxi"
    elif argent_joueur >= 150000:
        argent_joueur -= 150000
        vehicules_possedes.append("Taxi")
        vehicule_actuel = "Taxi"
        print("TAXI ACHETE !")
    else:
        print("ARGENT INSUFFISANT POUR LE TAXI.")

    actualiser_garage()

func choisir_velo():
    vehicule_actuel = "Velo"
    actualiser_garage()
