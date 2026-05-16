CREATE TABLE CHAINE (
    id_chaine    NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_chaine   VARCHAR2(100) NOT NULL,
    siege_social VARCHAR2(200) NOT NULL,
    pays         VARCHAR2(50)  DEFAULT 'Tunisie' NOT NULL,
    date_creation DATE         NOT NULL
);
CREATE TABLE SALON (
    id_salon      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom           VARCHAR2(100) NOT NULL,
    adresse       VARCHAR2(200) NOT NULL,
    ville         VARCHAR2(100) NOT NULL,
    code_postal   VARCHAR2(10),
    capacite      NUMBER        NOT NULL CHECK (capacite > 0),
    date_ouverture DATE         NOT NULL,
    statut        VARCHAR2(20)  DEFAULT 'actif' NOT NULL
                                CHECK (statut IN ('actif','ferme','renovation')),
    id_chaine     NUMBER        NOT NULL,
    CONSTRAINT fk_salon_chaine FOREIGN KEY (id_chaine) REFERENCES CHAINE(id_chaine)
);
CREATE TABLE TABLE_SALON (
    id_table      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero_table  NUMBER        NOT NULL,
    capacite      NUMBER        NOT NULL CHECK (capacite > 0),
    statut        VARCHAR2(20)  DEFAULT 'disponible' NOT NULL
                                CHECK (statut IN ('disponible','occupee','reservee','hors_service')),
    id_salon      NUMBER        NOT NULL,
    CONSTRAINT fk_table_salon FOREIGN KEY (id_salon) REFERENCES SALON(id_salon),
    CONSTRAINT uq_table_salon UNIQUE (id_salon, numero_table)
);
CREATE TABLE HORAIRE (
    id_horaire       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    jour_semaine     VARCHAR2(10) NOT NULL
                     CHECK (jour_semaine IN ('lun','mar','mer','jeu','ven','sam','dim')),
    heure_ouverture  VARCHAR2(5)  NOT NULL,
    heure_fermeture  VARCHAR2(5)  NOT NULL,
    id_salon         NUMBER       NOT NULL,
    CONSTRAINT fk_horaire_salon FOREIGN KEY (id_salon) REFERENCES SALON(id_salon),
    CONSTRAINT uq_horaire_salon UNIQUE (id_salon, jour_semaine, heure_ouverture)
);
CREATE TABLE POSTE (
    id_poste    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    libelle     VARCHAR2(100)  NOT NULL UNIQUE,
    salaire_base NUMBER(10,2)  NOT NULL CHECK (salaire_base >= 0),
    description VARCHAR2(255)
);
CREATE TABLE EMPLOYE (
    id_employe     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom            VARCHAR2(100) NOT NULL,
    prenom         VARCHAR2(100) NOT NULL,
    cin            VARCHAR2(20)  NOT NULL UNIQUE,
    date_naissance DATE          NOT NULL,
    email          VARCHAR2(150) NOT NULL UNIQUE,
    telephone      VARCHAR2(20),
    date_embauche  DATE          NOT NULL,
    statut         VARCHAR2(10)  DEFAULT 'actif' NOT NULL
                                 CHECK (statut IN ('actif','inactif','conge')),
    id_superviseur NUMBER,
    CONSTRAINT fk_employe_super FOREIGN KEY (id_superviseur) REFERENCES EMPLOYE(id_employe),
    CONSTRAINT chk_no_self_super CHECK (id_superviseur <> id_employe)
);
CREATE TABLE EMP_GERANT (
    id_employe       NUMBER PRIMARY KEY,
    objectif_ca      NUMBER(12,2),
    taux_bonus       NUMBER(5,2) CHECK (taux_bonus BETWEEN 0 AND 100),
    kpi_satisfaction NUMBER(4,2) CHECK (kpi_satisfaction BETWEEN 0 AND 10),
    CONSTRAINT fk_gerant_emp FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe)
);
CREATE TABLE EMP_PREPARATEUR (
    id_employe       NUMBER PRIMARY KEY,
    specialite       VARCHAR2(100) NOT NULL,
    certification    VARCHAR2(150),
    niveau_expertise VARCHAR2(20)  NOT NULL
                     CHECK (niveau_expertise IN ('junior','confirme','expert')),
    CONSTRAINT fk_prep_emp FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe)
);
CREATE TABLE EMP_SERVEUR (
    id_employe    NUMBER PRIMARY KEY,
    zone_salle    VARCHAR2(100),
    nb_tables_max NUMBER NOT NULL CHECK (nb_tables_max >= 1),
    CONSTRAINT fk_serveur_emp FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe)
);
CREATE TABLE EMP_RESP_STOCK (
    id_employe         NUMBER PRIMARY KEY,
    zone_responsabilite VARCHAR2(150),
    budget_mensuel     NUMBER(10,2) CHECK (budget_mensuel >= 0),
    CONSTRAINT fk_resp_emp FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe)
);
CREATE TABLE AFFECTATION (
    id_affectation     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_debut         DATE          NOT NULL,
    date_fin           DATE,
    salaire_individuel NUMBER(10,2)  NOT NULL CHECK (salaire_individuel >= 0),
    id_employe         NUMBER        NOT NULL,
    id_salon           NUMBER        NOT NULL,
    id_poste           NUMBER        NOT NULL,
    CONSTRAINT fk_affect_emp   FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe),
    CONSTRAINT fk_affect_salon FOREIGN KEY (id_salon)   REFERENCES SALON(id_salon),
    CONSTRAINT fk_affect_poste FOREIGN KEY (id_poste)   REFERENCES POSTE(id_poste),
    CONSTRAINT uq_affectation  UNIQUE (id_employe, id_salon, id_poste, date_debut)
);
CREATE TABLE REMPLACEMENT (
    id_employe_absent     NUMBER NOT NULL,
    id_employe_remplacant NUMBER NOT NULL,
    date_debut            DATE   NOT NULL,
    date_fin              DATE,
    CONSTRAINT pk_remplacement PRIMARY KEY (id_employe_absent, id_employe_remplacant, date_debut),
    CONSTRAINT fk_remp_absent  FOREIGN KEY (id_employe_absent)     REFERENCES EMPLOYE(id_employe),
    CONSTRAINT fk_remp_rempl   FOREIGN KEY (id_employe_remplacant) REFERENCES EMPLOYE(id_employe),
    CONSTRAINT chk_remp_diff   CHECK (id_employe_absent <> id_employe_remplacant)
);
CREATE TABLE NIVEAU_FIDELITE (
    id_niveau  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    libelle    VARCHAR2(20) NOT NULL UNIQUE
               CHECK (libelle IN ('Bronze','Argent','Or','Platine')),
    points_min NUMBER       NOT NULL CHECK (points_min >= 0),
    points_max NUMBER       NOT NULL,
    CONSTRAINT chk_niveau_points CHECK (points_max > points_min)
);
CREATE TABLE CLIENT (
    id_client       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom             VARCHAR2(100) NOT NULL,
    prenom          VARCHAR2(100) NOT NULL,
    email           VARCHAR2(150) NOT NULL UNIQUE,
    telephone       VARCHAR2(20),
    date_naissance  DATE,
    date_inscription DATE         NOT NULL,
    points_fidelite NUMBER        DEFAULT 0 NOT NULL CHECK (points_fidelite >= 0),
    id_niveau       NUMBER        NOT NULL,
    CONSTRAINT fk_client_niveau FOREIGN KEY (id_niveau) REFERENCES NIVEAU_FIDELITE(id_niveau)
);
CREATE TABLE RESERVATION (
    id_reservation NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_heure     TIMESTAMP    NOT NULL,
    nb_personnes   NUMBER       NOT NULL CHECK (nb_personnes > 0),
    duree_estimee  NUMBER       NOT NULL CHECK (duree_estimee BETWEEN 30 AND 180),
    statut         VARCHAR2(20) DEFAULT 'en_attente' NOT NULL
                                CHECK (statut IN ('en_attente','confirmee','annulee','honoree')),
    id_client      NUMBER       NOT NULL,
    id_salon       NUMBER       NOT NULL,
    CONSTRAINT fk_res_client FOREIGN KEY (id_client) REFERENCES CLIENT(id_client),
    CONSTRAINT fk_res_salon  FOREIGN KEY (id_salon)  REFERENCES SALON(id_salon)
);
CREATE TABLE RES_TABLE (
    id_reservation NUMBER NOT NULL,
    id_table       NUMBER NOT NULL,
    CONSTRAINT pk_res_table   PRIMARY KEY (id_reservation, id_table),
    CONSTRAINT fk_rt_res      FOREIGN KEY (id_reservation) REFERENCES RESERVATION(id_reservation),
    CONSTRAINT fk_rt_table    FOREIGN KEY (id_table)       REFERENCES TABLE_SALON(id_table)
);
CREATE TABLE CATEGORIE (
    id_categorie NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    libelle      VARCHAR2(100) NOT NULL UNIQUE,
    description  VARCHAR2(255)
);
CREATE TABLE PRODUIT (
    id_produit   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom          VARCHAR2(150)  NOT NULL,
    description  VARCHAR2(255),
    prix_vente   NUMBER(8,3)    NOT NULL CHECK (prix_vente >= 0),
    cout_revient NUMBER(8,3)    NOT NULL CHECK (cout_revient >= 0),
    statut       VARCHAR2(20)   DEFAULT 'disponible' NOT NULL
                                CHECK (statut IN ('disponible','indisponible','archive')),
    id_categorie NUMBER         NOT NULL,
    CONSTRAINT fk_produit_cat FOREIGN KEY (id_categorie) REFERENCES CATEGORIE(id_categorie),
    CONSTRAINT chk_prix_coherent CHECK (prix_vente >= cout_revient)
);
CREATE TABLE PROMOTION (
    id_promotion   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    libelle        VARCHAR2(150) NOT NULL,
    taux_reduction NUMBER(5,2)   NOT NULL CHECK (taux_reduction BETWEEN 0 AND 100),
    date_debut     DATE          NOT NULL,
    date_fin       DATE          NOT NULL,
    statut         VARCHAR2(15)  DEFAULT 'active' NOT NULL
                                 CHECK (statut IN ('active','expiree','suspendue')),
    CONSTRAINT chk_promo_dates CHECK (date_fin > date_debut)
);
CREATE TABLE PRODUIT_PROMOTION (
    id_produit   NUMBER NOT NULL,
    id_promotion NUMBER NOT NULL,
    CONSTRAINT pk_produit_promo PRIMARY KEY (id_produit, id_promotion),
    CONSTRAINT fk_pp_produit    FOREIGN KEY (id_produit)   REFERENCES PRODUIT(id_produit),
    CONSTRAINT fk_pp_promo      FOREIGN KEY (id_promotion) REFERENCES PROMOTION(id_promotion)
);
CREATE TABLE INGREDIENT (
    id_ingredient NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom           VARCHAR2(150) NOT NULL UNIQUE,
    unite_mesure  VARCHAR2(10)  NOT NULL
                  CHECK (unite_mesure IN ('g','kg','ml','l','unite')),
    description   VARCHAR2(255)
);
CREATE TABLE RECETTE (
    id_produit          NUMBER      NOT NULL,
    id_ingredient       NUMBER      NOT NULL,
    quantite_necessaire NUMBER(10,3) NOT NULL CHECK (quantite_necessaire > 0),
    CONSTRAINT pk_recette    PRIMARY KEY (id_produit, id_ingredient),
    CONSTRAINT fk_rec_produit FOREIGN KEY (id_produit)    REFERENCES PRODUIT(id_produit),
    CONSTRAINT fk_rec_ingred  FOREIGN KEY (id_ingredient) REFERENCES INGREDIENT(id_ingredient)
);
CREATE TABLE STOCK (
    id_salon            NUMBER       NOT NULL,
    id_ingredient       NUMBER       NOT NULL,
    quantite_disponible NUMBER(10,3) DEFAULT 0 NOT NULL CHECK (quantite_disponible >= 0),
    seuil_alerte        NUMBER(10,3) NOT NULL CHECK (seuil_alerte >= 0),
    CONSTRAINT pk_stock      PRIMARY KEY (id_salon, id_ingredient),
    CONSTRAINT fk_stock_salon FOREIGN KEY (id_salon)      REFERENCES SALON(id_salon),
    CONSTRAINT fk_stock_ingr  FOREIGN KEY (id_ingredient) REFERENCES INGREDIENT(id_ingredient)
);
CREATE TABLE COMMANDE (
    id_commande    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_commande  VARCHAR2(15)   NOT NULL
                   CHECK (type_commande IN ('sur_place','a_emporter')),
    statut         VARCHAR2(15)   DEFAULT 'en_cours' NOT NULL
                   CHECK (statut IN ('en_cours','servie','annulee','payee')),
    mode_paiement  VARCHAR2(20)   NOT NULL
                   CHECK (mode_paiement IN ('espece','carte','points_fidelite','bon_cadeau','mixte')),
    montant_total  NUMBER(10,3)   DEFAULT 0 NOT NULL,
    date_heure     TIMESTAMP      DEFAULT CURRENT_TIMESTAMP NOT NULL,
    id_salon       NUMBER         NOT NULL,
    id_client      NUMBER,
    id_table       NUMBER,
    id_employe     NUMBER         NOT NULL,
    CONSTRAINT fk_cmd_salon   FOREIGN KEY (id_salon)   REFERENCES SALON(id_salon),
    CONSTRAINT fk_cmd_client  FOREIGN KEY (id_client)  REFERENCES CLIENT(id_client),
    CONSTRAINT fk_cmd_table   FOREIGN KEY (id_table)   REFERENCES TABLE_SALON(id_table),
    CONSTRAINT fk_cmd_employe FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe)
);
CREATE TABLE LIGNE_COMMANDE (
    id_commande  NUMBER      NOT NULL,
    id_produit   NUMBER      NOT NULL,
    quantite     NUMBER      NOT NULL CHECK (quantite > 0),
    prix_unitaire NUMBER(8,3) NOT NULL CHECK (prix_unitaire >= 0),
    CONSTRAINT pk_ligne_commande PRIMARY KEY (id_commande, id_produit),
    CONSTRAINT fk_lc_commande    FOREIGN KEY (id_commande) REFERENCES COMMANDE(id_commande),
    CONSTRAINT fk_lc_produit     FOREIGN KEY (id_produit)  REFERENCES PRODUIT(id_produit)
);
CREATE TABLE MOUVEMENT_STOCK (
    id_mouvement    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_mouvement  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,
    type_mouvement  VARCHAR2(15) NOT NULL
                    CHECK (type_mouvement IN ('entree','sortie','ajustement','perte')),
    quantite        NUMBER(10,3) NOT NULL CHECK (quantite > 0),
    raison          VARCHAR2(255),
    id_salon        NUMBER       NOT NULL,
    id_ingredient   NUMBER       NOT NULL,
    id_employe      NUMBER       NOT NULL,
    CONSTRAINT fk_mvt_salon   FOREIGN KEY (id_salon)      REFERENCES SALON(id_salon),
    CONSTRAINT fk_mvt_ingred  FOREIGN KEY (id_ingredient) REFERENCES INGREDIENT(id_ingredient),
    CONSTRAINT fk_mvt_employe FOREIGN KEY (id_employe)    REFERENCES EMPLOYE(id_employe)
);
CREATE TABLE FOURNISSEUR (
    id_fournisseur NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom            VARCHAR2(150) NOT NULL,
    contact        VARCHAR2(150),
    email          VARCHAR2(150) UNIQUE,
    telephone      VARCHAR2(20),
    adresse        VARCHAR2(200),
    ville          VARCHAR2(100),
    pays           VARCHAR2(50)
);
CREATE TABLE APPROVISIONNEMENT (
    id_appro          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_appro        DATE         NOT NULL,
    quantite          NUMBER(10,3) NOT NULL CHECK (quantite > 0),
    prix_unitaire_achat NUMBER(8,3) NOT NULL CHECK (prix_unitaire_achat >= 0),
    id_salon          NUMBER       NOT NULL,
    id_ingredient     NUMBER       NOT NULL,
    id_fournisseur    NUMBER       NOT NULL,
    id_employe        NUMBER       NOT NULL,
    CONSTRAINT fk_appro_salon  FOREIGN KEY (id_salon)       REFERENCES SALON(id_salon),
    CONSTRAINT fk_appro_ingred FOREIGN KEY (id_ingredient)  REFERENCES INGREDIENT(id_ingredient),
    CONSTRAINT fk_appro_fourn  FOREIGN KEY (id_fournisseur) REFERENCES FOURNISSEUR(id_fournisseur),
    CONSTRAINT fk_appro_emp    FOREIGN KEY (id_employe)     REFERENCES EMPLOYE(id_employe)
);
INSERT INTO CHAINE (nom_chaine, siege_social, pays, date_creation)
VALUES ('TeaHouse', 'Avenue Habib Bourguiba, Tunis', 'Tunisie', DATE '2018-03-15');
INSERT INTO SALON (nom, adresse, ville, code_postal, capacite, date_ouverture, statut, id_chaine)
VALUES ('TeaHouse Tunis Centre', 'Av. Habib Bourguiba, 10', 'Tunis',    '1000', 60, DATE '2018-06-01', 'actif',      1);
INSERT INTO SALON (nom, adresse, ville, code_postal, capacite, date_ouverture, statut, id_chaine)
VALUES ('TeaHouse Sousse',       'Rue de la Corniche, 5',  'Sousse',   '4000', 45, DATE '2019-09-10', 'actif',      1);
INSERT INTO SALON (nom, adresse, ville, code_postal, capacite, date_ouverture, statut, id_chaine)
VALUES ('TeaHouse Sfax',         'Av. Farhat Hached, 22',  'Sfax',     '3000', 50, DATE '2020-02-20', 'actif',      1);
INSERT INTO SALON (nom, adresse, ville, code_postal, capacite, date_ouverture, statut, id_chaine)
VALUES ('TeaHouse Hammamet',     'Route Touristique, 8',   'Hammamet', '8050', 40, DATE '2021-05-01', 'renovation', 1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('lun','08:00','22:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('mar','08:00','22:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('mer','08:00','22:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('jeu','08:00','22:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('ven','08:00','23:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('sam','09:00','23:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('dim','10:00','21:00',1);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('lun','09:00','21:00',2);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('ven','09:00','23:00',2);
INSERT INTO HORAIRE (jour_semaine, heure_ouverture, heure_fermeture, id_salon) VALUES ('sam','09:00','23:00',2);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (1, 2, 'disponible', 1);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (2, 4, 'disponible', 1);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (3, 4, 'occupee',    1);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (4, 6, 'disponible', 1);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (5, 2, 'hors_service',1);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (1, 4, 'disponible', 2);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (2, 6, 'disponible', 2);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (3, 2, 'reservee',   2);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (1, 4, 'disponible', 3);
INSERT INTO TABLE_SALON (numero_table, capacite, statut, id_salon) VALUES (2, 4, 'disponible', 3);
INSERT INTO POSTE (libelle, salaire_base, description) VALUES ('Gérant',           2500.00, 'Responsable du salon');
INSERT INTO POSTE (libelle, salaire_base, description) VALUES ('Préparateur',      1500.00, 'Maître de thé / préparateur');
INSERT INTO POSTE (libelle, salaire_base, description) VALUES ('Serveur',          1200.00, 'Service en salle');
INSERT INTO POSTE (libelle, salaire_base, description) VALUES ('Responsable Stock',1400.00, 'Gestion des approvisionnements');
INSERT INTO POSTE (libelle, salaire_base, description) VALUES ('Agent Nettoyage',  900.00,  'Entretien et propreté');
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Belhaj',   'Karim',   '08123456', DATE '1980-04-12', 'karim.belhaj@teahouse.tn',   '55100100', DATE '2018-01-10', 'actif', NULL);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Mansouri', 'Sonia',   '09234567', DATE '1985-07-22', 'sonia.mansouri@teahouse.tn', '55200200', DATE '2018-05-15', 'actif', 1);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Trabelsi', 'Mohamed', '10345678', DATE '1982-11-05', 'med.trabelsi@teahouse.tn',   '55300300', DATE '2019-08-01', 'actif', 1);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Chebbi',   'Leila',   '11456789', DATE '1988-03-18', 'leila.chebbi@teahouse.tn',   '55400400', DATE '2020-01-05', 'actif', 1);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Zarrouq',  'Aymen',   '12567890', DATE '1990-09-30', 'aymen.zarrouq@teahouse.tn',  '55500500', DATE '2018-06-01', 'actif', 2);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Gharbi',   'Nadia',   '13678901', DATE '1993-02-14', 'nadia.gharbi@teahouse.tn',   '55600600', DATE '2019-09-15', 'actif', 3);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Jlassi',   'Youssef', '14789012', DATE '1995-06-25', 'youssef.jlassi@teahouse.tn', '55700700', DATE '2018-06-10', 'actif', 2);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Agrebi',   'Rim',     '15890123', DATE '1997-01-08', 'rim.agrebi@teahouse.tn',     '55800800', DATE '2019-10-01', 'actif', 3);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Touati',   'Hamza',   '16901234', DATE '1996-12-20', 'hamza.touati@teahouse.tn',   '55900900', DATE '2020-03-01', 'actif', 4);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Ferchichi','Salma',   '17012345', DATE '1991-08-17', 'salma.ferchichi@teahouse.tn','56100100', DATE '2018-07-01', 'actif', 2);
INSERT INTO EMPLOYE (nom, prenom, cin, date_naissance, email, telephone, date_embauche, statut, id_superviseur)
VALUES ('Kouki',    'Ramzi',   '18123456', DATE '1989-05-03', 'ramzi.kouki@teahouse.tn',    '56200200', DATE '2019-11-01', 'actif', 3);
INSERT INTO EMP_GERANT (id_employe, objectif_ca, taux_bonus, kpi_satisfaction) VALUES (2, 50000, 8.5, 8.7);
INSERT INTO EMP_GERANT (id_employe, objectif_ca, taux_bonus, kpi_satisfaction) VALUES (3, 40000, 7.0, 7.9);
INSERT INTO EMP_GERANT (id_employe, objectif_ca, taux_bonus, kpi_satisfaction) VALUES (4, 35000, 6.5, 8.2);
INSERT INTO EMP_PREPARATEUR (id_employe, specialite, certification, niveau_expertise) VALUES (5, 'Thés chinois', 'Certificat Gongfu Cha', 'expert');
INSERT INTO EMP_PREPARATEUR (id_employe, specialite, certification, niveau_expertise) VALUES (6, 'Infusions locales', NULL, 'confirme');
INSERT INTO EMP_SERVEUR (id_employe, zone_salle, nb_tables_max) VALUES (7, 'Zone A - Terrasse', 5);
INSERT INTO EMP_SERVEUR (id_employe, zone_salle, nb_tables_max) VALUES (8, 'Zone B - Intérieur', 6);
INSERT INTO EMP_SERVEUR (id_employe, zone_salle, nb_tables_max) VALUES (9, 'Zone A - Salle', 4);
INSERT INTO EMP_RESP_STOCK (id_employe, zone_responsabilite, budget_mensuel) VALUES (10, 'Entrepôt Tunis',  3000);
INSERT INTO EMP_RESP_STOCK (id_employe, zone_responsabilite, budget_mensuel) VALUES (11, 'Entrepôt Sousse', 2500);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2018-05-15', NULL, 2700, 2, 1, 1);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2019-08-01', NULL, 2600, 3, 2, 1);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2020-01-05', NULL, 2550, 4, 3, 1);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2018-06-01', NULL, 1600, 5, 1, 2);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2019-09-15', NULL, 1550, 6, 2, 2);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2018-06-10', NULL, 1250, 7, 1, 3);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2019-10-01', NULL, 1250, 8, 2, 3);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2020-03-01', NULL, 1200, 9, 3, 3);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2018-07-01', NULL, 1450, 10, 1, 4);
INSERT INTO AFFECTATION (date_debut, date_fin, salaire_individuel, id_employe, id_salon, id_poste)
VALUES (DATE '2019-11-01', NULL, 1420, 11, 2, 4);
INSERT INTO REMPLACEMENT (id_employe_absent, id_employe_remplacant, date_debut, date_fin)
VALUES (7, 9, DATE '2025-11-10', DATE '2025-11-20');
INSERT INTO REMPLACEMENT (id_employe_absent, id_employe_remplacant, date_debut, date_fin)
VALUES (9, 7, DATE '2025-11-10', DATE '2025-11-20');
INSERT INTO NIVEAU_FIDELITE (libelle, points_min, points_max) VALUES ('Bronze',  0,   99);
INSERT INTO NIVEAU_FIDELITE (libelle, points_min, points_max) VALUES ('Argent',  100, 299);
INSERT INTO NIVEAU_FIDELITE (libelle, points_min, points_max) VALUES ('Or',      300, 699);
INSERT INTO NIVEAU_FIDELITE (libelle, points_min, points_max) VALUES ('Platine', 700, 99999);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Ben Ali',  'Sara',    'sara.benali@mail.tn',  '55111111', DATE '1995-04-10', DATE '2022-01-15',  320, 3);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Hamdi',    'Khalil',  'khalil.hamdi@mail.tn', '55222222', DATE '1988-11-22', DATE '2021-06-20',  750, 4);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Miled',    'Ines',    'ines.miled@mail.tn',   '55333333', DATE '2000-02-14', DATE '2023-03-05',   45, 1);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Saidi',    'Fares',   'fares.saidi@mail.tn',  '55444444', DATE '1979-08-30', DATE '2022-09-01',  210, 2);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Charfi',   'Mariem',  'mariem.charfi@mail.tn','55555555', DATE '1992-06-18', DATE '2023-11-12',  580, 3);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Baccouche','Tarek',   'tarek.bac@mail.tn',    '55666666', DATE '1986-12-05', DATE '2021-02-28',  820, 4);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Dridi',    'Amira',   'amira.dridi@mail.tn',  '55777777', DATE '1998-09-09', DATE '2024-01-10',   10, 1);
INSERT INTO CLIENT (nom, prenom, email, telephone, date_naissance, date_inscription, points_fidelite, id_niveau)
VALUES ('Smaoui',   'Chedi',   'chedi.smaoui@mail.tn', '55888888', DATE '1991-03-25', DATE '2022-07-19',  150, 2);
INSERT INTO RESERVATION (date_heure, nb_personnes, duree_estimee, statut, id_client, id_salon)
VALUES (TIMESTAMP '2026-03-25 14:00:00', 4, 90, 'confirmee', 1, 1);
INSERT INTO RESERVATION (date_heure, nb_personnes, duree_estimee, statut, id_client, id_salon)
VALUES (TIMESTAMP '2026-03-25 18:00:00', 2, 60, 'en_attente', 2, 1);
INSERT INTO RESERVATION (date_heure, nb_personnes, duree_estimee, statut, id_client, id_salon)
VALUES (TIMESTAMP '2026-03-26 12:00:00', 6, 120, 'confirmee', 3, 2);
INSERT INTO RESERVATION (date_heure, nb_personnes, duree_estimee, statut, id_client, id_salon)
VALUES (TIMESTAMP '2026-03-20 10:00:00', 3, 60, 'honoree', 4, 1);
INSERT INTO RESERVATION (date_heure, nb_personnes, duree_estimee, statut, id_client, id_salon)
VALUES (TIMESTAMP '2026-03-18 16:00:00', 2, 45, 'annulee', 5, 2);
INSERT INTO RESERVATION (date_heure, nb_personnes, duree_estimee, statut, id_client, id_salon)
VALUES (TIMESTAMP '2026-03-27 20:00:00', 5, 150, 'en_attente', 6, 3);
INSERT INTO RES_TABLE (id_reservation, id_table) VALUES (1, 2);
INSERT INTO RES_TABLE (id_reservation, id_table) VALUES (2, 1);
INSERT INTO RES_TABLE (id_reservation, id_table) VALUES (3, 6);
INSERT INTO RES_TABLE (id_reservation, id_table) VALUES (3, 7);
INSERT INTO RES_TABLE (id_reservation, id_table) VALUES (4, 4);
INSERT INTO RES_TABLE (id_reservation, id_table) VALUES (6, 9);
INSERT INTO CATEGORIE (libelle, description) VALUES ('Thés noirs',      'Thés noirs classiques et aromatisés');
INSERT INTO CATEGORIE (libelle, description) VALUES ('Thés verts',      'Thés verts de Chine et du Japon');
INSERT INTO CATEGORIE (libelle, description) VALUES ('Infusions',       'Tisanes et infusions aux herbes');
INSERT INTO CATEGORIE (libelle, description) VALUES ('Pâtisseries',     'Gâteaux et pâtisseries maison');
INSERT INTO CATEGORIE (libelle, description) VALUES ('Thés spéciaux',   'Thés rares et grands crus');
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Earl Grey Premium',    'Thé noir bergamote, grand cru', 8.500, 2.500, 'disponible', 1);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Darjeeling First Flush','Thé noir Inde, 1ère récolte',  9.000, 3.000, 'disponible', 1);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Sencha Japonais',       'Thé vert japonais doux',        7.500, 2.000, 'disponible', 2);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Gunpowder Menthe',      'Thé vert à la menthe fraîche',  6.000, 1.800, 'disponible', 2);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Infusion Hibiscus',     'Hibiscus, cynorrhodon, citron', 5.500, 1.500, 'disponible', 3);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Chamomille Dorée',      'Camomille et miel',             5.000, 1.200, 'disponible', 3);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Baklava Maison',        'Miel, pistaches, pâte filo',    4.500, 1.500, 'disponible', 4);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Makroud Dattes',        'Gâteau traditionnel aux dattes',3.500, 1.000, 'disponible', 4);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Pu-Erh Vintage 2015',  'Thé fermenté rare, 10 ans',    15.000, 5.000, 'disponible', 5);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Gyokuro Impérial',      'Thé vert ombré japonais',       12.000, 4.000, 'disponible', 5);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Rooibos Vanille',       'Infusion Afrique du Sud',        5.500, 1.600, 'indisponible', 3);
INSERT INTO PRODUIT (nom, description, prix_vente, cout_revient, statut, id_categorie)
VALUES ('Sablé Citron',          'Biscuit artisanal citron',       2.500, 0.700, 'disponible', 4);
INSERT INTO PROMOTION (libelle, taux_reduction, date_debut, date_fin, statut)
VALUES ('Happy Hour Thés',      15, DATE '2026-03-01', DATE '2026-03-31', 'active');
INSERT INTO PROMOTION (libelle, taux_reduction, date_debut, date_fin, statut)
VALUES ('Ramadan Spécial',      20, DATE '2026-03-15', DATE '2026-04-15', 'active');
INSERT INTO PROMOTION (libelle, taux_reduction, date_debut, date_fin, statut)
VALUES ('Été TeaHouse',         10, DATE '2025-07-01', DATE '2025-08-31', 'expiree');
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (1, 1);
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (3, 1);
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (4, 1);
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (7, 2);
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (8, 2);
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (1, 3);
INSERT INTO PRODUIT_PROMOTION (id_produit, id_promotion) VALUES (2, 3);
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Feuilles Earl Grey',    'g',    'Thé noir aromatisé bergamote');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Feuilles Darjeeling',   'g',    'Thé noir indien');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Feuilles Sencha',       'g',    'Thé vert japonais');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Feuilles Gunpowder',    'g',    'Thé vert roulé');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Menthe fraîche',        'g',    'Menthe du marché local');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Hibiscus séché',        'g',    'Fleurs d hibiscus');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Camomille séchée',      'g',    'Fleurs de camomille');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Miel naturel',          'ml',   'Miel toutes fleurs');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Pistaches',             'g',    'Pistaches décortiquées');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Pâte filo',            'g',    'Feuilles de pâte filo');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Dattes Deglet Nour',   'g',    'Dattes tunisiennes');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Semoule fine',         'g',    'Semoule de blé fine');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Eau minérale',         'ml',   'Eau de source');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Sucre',               'g',    'Sucre blanc raffiné');
INSERT INTO INGREDIENT (nom, unite_mesure, description) VALUES ('Citron',              'unite', 'Citron frais');
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (1,  1,  5);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (1,  13, 250);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (2,  2,  5);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (2,  13, 250);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (3,  3,  4);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (3,  13, 200);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (4,  4,  4);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (4,  5,  10);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (4,  13, 200);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (5,  6,  6);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (5,  15, 0.5);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (6,  7,  5);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (6,  8,  15);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (7,  9,  30);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (7,  10, 40);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (7,  8,  20);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (8,  11, 50);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (8,  12, 30);
INSERT INTO RECETTE (id_produit, id_ingredient, quantite_necessaire) VALUES (8,  8,  10);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 1,  500,  100);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 2,  300,   80);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 3,  400,  100);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 4,  250,   80);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 5,   70,   80);  
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 9,  200,  100);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 10, 350,   50);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 11, 600,  150);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 13, 5000, 500);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (1, 14, 800,  200);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (2, 1,  300,  100);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (2, 3,  200,   80);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (2, 5,   30,   50);  
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (2, 13, 3000, 400);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (3, 1,  150,  100);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (3, 11, 400,  150);
INSERT INTO STOCK (id_salon, id_ingredient, quantite_disponible, seuil_alerte) VALUES (3, 13, 2000, 400);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'payee', 'carte',          27.000, TIMESTAMP '2026-03-20 10:30:00', 1, 1, 2, 7);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'payee', 'espece',         24.500, TIMESTAMP '2026-03-20 14:00:00', 1, 2, 3, 7);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('a_emporter','payee', 'carte',           8.500, TIMESTAMP '2026-03-21 09:00:00', 1, 3, NULL, 7);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'payee', 'points_fidelite',18.000, TIMESTAMP '2026-03-21 16:00:00', 2, 4, 6, 8);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'payee', 'carte',          42.000, TIMESTAMP '2026-03-22 12:00:00', 1, 6, 4, 7);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('a_emporter','payee', 'espece',         12.000, TIMESTAMP '2026-03-22 17:30:00', 2, 5, NULL, 8);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'en_cours','carte',        15.000, TIMESTAMP '2026-03-24 11:00:00', 1, 1, 2, 7);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'annulee','espece',         9.000, TIMESTAMP '2026-03-23 13:00:00', 3, 7, 9, 9);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('a_emporter','payee', 'carte',          30.000, TIMESTAMP '2026-03-23 18:00:00', 1, 8, NULL, 7);
INSERT INTO COMMANDE (type_commande, statut, mode_paiement, montant_total, date_heure, id_salon, id_client, id_table, id_employe)
VALUES ('sur_place', 'payee', 'carte',          33.500, TIMESTAMP '2026-03-24 15:00:00', 2, 2, 6, 8);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (1, 1, 2, 8.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (1, 7, 2, 4.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (2, 3, 2, 7.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (2, 8, 3, 3.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (3, 1, 1, 8.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (4, 4, 2, 6.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (4, 6, 1, 5.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (5, 9, 2,15.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (5, 7, 2, 4.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (5,10, 1,12.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (6, 4, 2, 6.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (7, 1, 1, 8.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (7, 8, 2, 3.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (8, 5, 1, 5.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (8, 6, 1, 5.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (9, 3, 2, 7.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (9, 2, 2, 9.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (10,4, 2, 6.000);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (10,7, 3, 4.500);
INSERT INTO LIGNE_COMMANDE (id_commande, id_produit, quantite, prix_unitaire) VALUES (10,8, 2, 3.500);
INSERT INTO MOUVEMENT_STOCK (type_mouvement, quantite, raison, id_salon, id_ingredient, id_employe)
VALUES ('entree',  500, 'Approvisionnement Mars 2026',      1, 1, 10);
INSERT INTO MOUVEMENT_STOCK (type_mouvement, quantite, raison, id_salon, id_ingredient, id_employe)
VALUES ('sortie',   20, 'Consommation journalière Earl Grey',1, 1, 7);
INSERT INTO MOUVEMENT_STOCK (type_mouvement, quantite, raison, id_salon, id_ingredient, id_employe)
VALUES ('sortie',   15, 'Consommation Gunpowder',           1, 4, 7);
INSERT INTO MOUVEMENT_STOCK (type_mouvement, quantite, raison, id_salon, id_ingredient, id_employe)
VALUES ('perte',    10, 'Produit avarié / menthe',          1, 5, 10);
INSERT INTO MOUVEMENT_STOCK (type_mouvement, quantite, raison, id_salon, id_ingredient, id_employe)
VALUES ('entree',  300, 'Approvisionnement Sousse',         2, 1, 11);
INSERT INTO MOUVEMENT_STOCK (type_mouvement, quantite, raison, id_salon, id_ingredient, id_employe)
VALUES ('ajustement',5, 'Inventaire correction stock',      2, 5, 11);
INSERT INTO FOURNISSEUR (nom, contact, email, telephone, adresse, ville, pays)
VALUES ('Thés & Saveurs Import',  'Ali Chouari',    'contact@thes-saveurs.tn', '71100200', 'Zone Industrielle Mégrine', 'Tunis',  'Tunisie');
INSERT INTO FOURNISSEUR (nom, contact, email, telephone, adresse, ville, pays)
VALUES ('Jardins d Orient SARL',  'Fatma Rezgui',   'info@jardins-orient.tn',  '73200300', 'Av. Farhat Hached, 12',     'Sousse', 'Tunisie');
INSERT INTO FOURNISSEUR (nom, contact, email, telephone, adresse, ville, pays)
VALUES ('Pâtisserie Pro Sfax',    'Hedi Triki',     'pro@patisserie-sfax.tn',  '74300400', 'Rue des Artisans, 5',       'Sfax',   'Tunisie');
INSERT INTO FOURNISSEUR (nom, contact, email, telephone, adresse, ville, pays)
VALUES ('Global Tea Imports',     'James Liu',      'j.liu@globaltea.com',     NULL,        '15 Rue du Commerce',        'Paris',  'France');
INSERT INTO APPROVISIONNEMENT (date_appro, quantite, prix_unitaire_achat, id_salon, id_ingredient, id_fournisseur, id_employe)
VALUES (DATE '2026-03-01', 500, 0.120, 1, 1, 1, 10);
INSERT INTO APPROVISIONNEMENT (date_appro, quantite, prix_unitaire_achat, id_salon, id_ingredient, id_fournisseur, id_employe)
VALUES (DATE '2026-03-01', 300, 0.150, 1, 2, 1, 10);
INSERT INTO APPROVISIONNEMENT (date_appro, quantite, prix_unitaire_achat, id_salon, id_ingredient, id_fournisseur, id_employe)
VALUES (DATE '2026-03-05', 200, 0.800, 1, 9, 3,  2);
INSERT INTO APPROVISIONNEMENT (date_appro, quantite, prix_unitaire_achat, id_salon, id_ingredient, id_fournisseur, id_employe)
VALUES (DATE '2026-03-10', 300, 0.110, 2, 1, 2, 11);
INSERT INTO APPROVISIONNEMENT (date_appro, quantite, prix_unitaire_achat, id_salon, id_ingredient, id_fournisseur, id_employe)
VALUES (DATE '2026-03-15', 150, 0.130, 3, 1, 2,  4);
COMMIT;
SELECT id_salon, nom, ville, capacite, date_ouverture
FROM   SALON
WHERE  statut = 'actif'
ORDER BY ville;
SELECT p.nom AS produit, c.libelle AS categorie,
       p.prix_vente, p.cout_revient,
       ROUND((p.prix_vente - p.cout_revient) / p.prix_vente * 100, 1) AS marge_pct
FROM   PRODUIT   p
JOIN   CATEGORIE c ON c.id_categorie = p.id_categorie
WHERE  p.statut = 'disponible'
ORDER BY p.prix_vente DESC;
SELECT e.nom, e.prenom, po.libelle AS poste, a.salaire_individuel
FROM   EMPLOYE    e
JOIN   AFFECTATION a  ON a.id_employe = e.id_employe AND a.date_fin IS NULL
JOIN   POSTE       po ON po.id_poste  = a.id_poste
JOIN   SALON       s  ON s.id_salon   = a.id_salon
WHERE  s.ville = 'Tunis'
ORDER BY po.libelle, e.nom;
SELECT r.id_reservation, cl.nom || ' ' || cl.prenom AS client,
       s.nom AS salon, r.date_heure, r.nb_personnes, r.duree_estimee, r.statut
FROM   RESERVATION r
JOIN   CLIENT cl ON cl.id_client = r.id_client
JOIN   SALON   s  ON s.id_salon  = r.id_salon
WHERE  r.statut IN ('confirmee','en_attente')
  AND  r.date_heure >= CURRENT_TIMESTAMP
  AND  r.date_heure <  CURRENT_TIMESTAMP + INTERVAL '7' DAY
ORDER BY r.date_heure;
SELECT s.nom AS salon, i.nom AS ingredient,
       st.quantite_disponible, st.seuil_alerte,
       st.seuil_alerte - st.quantite_disponible AS ecart
FROM   STOCK      st
JOIN   SALON      s  ON s.id_salon      = st.id_salon
JOIN   INGREDIENT i  ON i.id_ingredient = st.id_ingredient
WHERE  st.quantite_disponible <= st.seuil_alerte
ORDER BY ecart DESC;
SELECT s.nom AS salon, s.ville,
       COUNT(c.id_commande)  AS nb_commandes,
       SUM(c.montant_total)  AS chiffre_affaires,
       ROUND(AVG(c.montant_total), 3) AS panier_moyen
FROM   COMMANDE c
JOIN   SALON    s ON s.id_salon = c.id_salon
WHERE  c.statut = 'payee'
GROUP BY s.nom, s.ville
ORDER BY chiffre_affaires DESC;
SELECT p.nom AS produit, c.libelle AS categorie,
       SUM(lc.quantite)                    AS qte_vendue,
       SUM(lc.quantite * lc.prix_unitaire) AS ca_genere
FROM   LIGNE_COMMANDE lc
JOIN   PRODUIT        p  ON p.id_produit   = lc.id_produit
JOIN   CATEGORIE      c  ON c.id_categorie = p.id_categorie
JOIN   COMMANDE       co ON co.id_commande = lc.id_commande
WHERE  co.statut = 'payee'
GROUP BY p.nom, c.libelle
ORDER BY qte_vendue DESC;
SELECT nf.libelle AS niveau,
       COUNT(cl.id_client)       AS nb_clients,
       SUM(cl.points_fidelite)   AS total_points,
       ROUND(AVG(cl.points_fidelite), 0) AS points_moy
FROM   CLIENT         cl
JOIN   NIVEAU_FIDELITE nf ON nf.id_niveau = cl.id_niveau
GROUP BY nf.libelle, nf.id_niveau
ORDER BY nf.id_niveau;
SELECT e.nom || ' ' || e.prenom AS serveur,
       s.nom AS salon,
       COUNT(c.id_commande) AS nb_commandes,
       SUM(c.montant_total) AS ca_servi,
       ROUND(AVG(c.montant_total), 3) AS panier_moyen
FROM   EMPLOYE  e
JOIN   COMMANDE c ON c.id_employe = e.id_employe AND c.statut = 'payee'
JOIN   SALON    s ON s.id_salon   = c.id_salon
GROUP BY e.nom, e.prenom, s.nom
HAVING COUNT(c.id_commande) > 0
ORDER BY ca_servi DESC;
SELECT c.libelle AS categorie,
       COUNT(p.id_produit) AS nb_produits,
       ROUND(AVG(p.prix_vente - p.cout_revient), 3) AS marge_moy,
       ROUND(AVG((p.prix_vente - p.cout_revient) / p.prix_vente * 100), 1) AS marge_pct_moy
FROM   CATEGORIE c
JOIN   PRODUIT   p ON p.id_categorie = c.id_categorie
WHERE  p.statut <> 'archive'
GROUP BY c.libelle
HAVING COUNT(p.id_produit) >= 1
ORDER BY marge_moy DESC;
SELECT s.nom AS salon,
       COUNT(r.id_reservation) AS total_reserv,
       SUM(CASE WHEN r.statut = 'annulee' THEN 1 ELSE 0 END) AS nb_annulees,
       ROUND(SUM(CASE WHEN r.statut = 'annulee' THEN 1 ELSE 0 END)
             / COUNT(r.id_reservation) * 100, 1) AS taux_annulation_pct
FROM   RESERVATION r
JOIN   SALON       s ON s.id_salon = r.id_salon
GROUP BY s.nom
ORDER BY taux_annulation_pct DESC;
SELECT co.id_commande, co.date_heure, co.type_commande, co.mode_paiement,
       cl.nom || ' ' || cl.prenom AS client,
       e.nom  || ' ' || e.prenom  AS serveur,
       p.nom  AS produit,
       lc.quantite, lc.prix_unitaire,
       lc.quantite * lc.prix_unitaire AS sous_total,
       co.montant_total
FROM   COMMANDE       co
JOIN   LIGNE_COMMANDE lc ON lc.id_commande = co.id_commande
JOIN   PRODUIT        p  ON p.id_produit   = lc.id_produit
LEFT JOIN CLIENT      cl ON cl.id_client   = co.id_client
JOIN   EMPLOYE        e  ON e.id_employe   = co.id_employe
WHERE  co.id_commande = 5
ORDER BY p.nom;
SELECT cl.nom || ' ' || cl.prenom AS client,
       nf.libelle AS niveau,
       SUM(c.montant_total) AS depense_totale
FROM   CLIENT         cl
JOIN   COMMANDE       c  ON c.id_client = cl.id_client AND c.statut = 'payee'
JOIN   NIVEAU_FIDELITE nf ON nf.id_niveau = cl.id_niveau
GROUP BY cl.nom, cl.prenom, nf.libelle
HAVING SUM(c.montant_total) > (
    SELECT AVG(montant_total) FROM COMMANDE WHERE statut = 'payee'
)
ORDER BY depense_totale DESC;
SELECT pr.libelle AS promotion, pr.taux_reduction || '%' AS reduction,
       pr.date_debut, pr.date_fin,
       p.nom AS produit, p.prix_vente,
       ROUND(p.prix_vente * (1 - pr.taux_reduction / 100), 3) AS prix_apres_reduction
FROM   PROMOTION      pr
JOIN   PRODUIT_PROMOTION pp ON pp.id_promotion = pr.id_promotion
JOIN   PRODUIT         p   ON p.id_produit     = pp.id_produit
WHERE  pr.statut = 'active'
  AND  SYSDATE BETWEEN pr.date_debut AND pr.date_fin
ORDER BY pr.libelle, p.nom;
SELECT e.nom || ' ' || e.prenom   AS employe,
       po.libelle                  AS poste_employe,
       s.nom || ' ' || s.prenom   AS superviseur
FROM   EMPLOYE  e
JOIN   AFFECTATION a  ON a.id_employe = e.id_employe AND a.date_fin IS NULL
JOIN   POSTE       po ON po.id_poste  = a.id_poste
LEFT JOIN EMPLOYE  s  ON s.id_employe = e.id_superviseur
ORDER BY superviseur NULLS FIRST, employe;
SELECT i.nom AS ingredient, i.unite_mesure
FROM   INGREDIENT i
LEFT JOIN RECETTE  r ON r.id_ingredient = i.id_ingredient
LEFT JOIN PRODUIT  p ON p.id_produit = r.id_produit AND p.statut = 'disponible'
WHERE  p.id_produit IS NULL
ORDER BY i.nom;
SELECT cl.nom || ' ' || cl.prenom AS client,
       cl.email, cl.points_fidelite, nf.libelle AS niveau
FROM   CLIENT         cl
JOIN   NIVEAU_FIDELITE nf ON nf.id_niveau = cl.id_niveau
WHERE  EXISTS (SELECT 1 FROM RESERVATION r WHERE r.id_client = cl.id_client)
  AND  EXISTS (SELECT 1 FROM COMMANDE    c WHERE c.id_client = cl.id_client AND c.statut = 'payee')
ORDER BY cl.points_fidelite DESC;
SELECT p.nom AS produit, c.libelle AS categorie, p.prix_vente, p.statut
FROM   PRODUIT   p
JOIN   CATEGORIE c ON c.id_categorie = p.id_categorie
WHERE  NOT EXISTS (
    SELECT 1 FROM LIGNE_COMMANDE lc
    JOIN COMMANDE co ON co.id_commande = lc.id_commande
    WHERE lc.id_produit = p.id_produit AND co.statut = 'payee'
)
ORDER BY c.libelle, p.nom;
SELECT f.nom AS fournisseur, f.ville,
       COUNT(a.id_appro)                     AS nb_appros,
       SUM(a.quantite * a.prix_unitaire_achat) AS montant_total_achat
FROM   FOURNISSEUR      f
JOIN   APPROVISIONNEMENT a ON a.id_fournisseur = f.id_fournisseur
GROUP BY f.nom, f.ville
ORDER BY montant_total_achat DESC;
SELECT e.nom || ' ' || e.prenom AS employe_remplacant,
       ea.nom || ' ' || ea.prenom AS employe_absent,
       r.date_debut, r.date_fin
FROM   REMPLACEMENT rp
JOIN   EMPLOYE e  ON e.id_employe  = rp.id_employe_remplacant
JOIN   EMPLOYE ea ON ea.id_employe = rp.id_employe_absent
WHERE  rp.id_employe_remplacant IN (
    SELECT id_employe_remplacant FROM REMPLACEMENT WHERE date_fin IS NULL
);
SELECT produit, ca_genere,
       ROUND(ca_genere / SUM(ca_genere) OVER () * 100, 2) AS pct_ca,
       ROUND(SUM(ca_genere) OVER (ORDER BY ca_genere DESC
             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(ca_genere) OVER () * 100, 2) AS pct_cumule,
       CASE
           WHEN SUM(ca_genere) OVER (ORDER BY ca_genere DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
                / SUM(ca_genere) OVER () <= 0.80 THEN 'A'
           WHEN SUM(ca_genere) OVER (ORDER BY ca_genere DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
                / SUM(ca_genere) OVER () <= 0.95 THEN 'B'
           ELSE 'C'
       END AS classe_abc
FROM (
    SELECT p.nom AS produit,
           SUM(lc.quantite * lc.prix_unitaire) AS ca_genere
    FROM   LIGNE_COMMANDE lc
    JOIN   COMMANDE co ON co.id_commande = lc.id_commande AND co.statut = 'payee'
    JOIN   PRODUIT   p  ON p.id_produit  = lc.id_produit
    GROUP BY p.nom
) sub
ORDER BY ca_genere DESC;
SELECT s.nom AS salon, s.ville,
       SUM(c.montant_total) AS ca_mensuel,
       RANK() OVER (ORDER BY SUM(c.montant_total) DESC) AS rang,
       ROUND(SUM(c.montant_total) / MAX(g.objectif_ca) * 100, 1) AS pct_objectif
FROM   COMMANDE    c
JOIN   SALON       s ON s.id_salon   = c.id_salon
JOIN   AFFECTATION a ON a.id_salon   = s.id_salon AND a.date_fin IS NULL
JOIN   POSTE       p ON p.id_poste   = a.id_poste AND p.libelle = 'Gérant'
JOIN   EMP_GERANT  g ON g.id_employe = a.id_employe
WHERE  c.statut = 'payee'
  AND  EXTRACT(MONTH FROM c.date_heure) = EXTRACT(MONTH FROM SYSDATE)
  AND  EXTRACT(YEAR  FROM c.date_heure) = EXTRACT(YEAR  FROM SYSDATE)
GROUP BY s.nom, s.ville
ORDER BY rang;
SELECT jour,
       ca_journalier,
       LAG(ca_journalier, 1) OVER (ORDER BY jour) AS ca_veille,
       ROUND(ca_journalier
             - LAG(ca_journalier, 1) OVER (ORDER BY jour), 3) AS variation,
       CASE
           WHEN ca_journalier < LAG(ca_journalier, 1) OVER (ORDER BY jour)
           THEN '▼ Baisse'
           ELSE '▲ Hausse'
       END AS tendance
FROM (
    SELECT TRUNC(date_heure) AS jour,
           SUM(montant_total) AS ca_journalier
    FROM   COMMANDE
    WHERE  statut = 'payee'
    GROUP BY TRUNC(date_heure)
) daily
ORDER BY jour;
WITH cout_recette AS (
    SELECT r.id_produit,
           SUM(r.quantite_necessaire * 0.010) AS cout_matiere_estime
    FROM   RECETTE r
    GROUP BY r.id_produit
)
SELECT p.nom AS produit,
       p.prix_vente,
       p.cout_revient AS cout_declare,
       ROUND(cr.cout_matiere_estime, 3) AS cout_matiere_calcule,
       ROUND(p.prix_vente - p.cout_revient, 3) AS marge_nette,
       ROUND((p.prix_vente - p.cout_revient) / p.prix_vente * 100, 1) AS marge_pct
FROM   PRODUIT    p
JOIN   cout_recette cr ON cr.id_produit = p.id_produit
WHERE  p.statut = 'disponible'
ORDER BY marge_pct DESC;
WITH points_actuels AS (
    SELECT cl.id_client,
           cl.nom || ' ' || cl.prenom AS client,
           cl.points_fidelite,
           nf.libelle AS niveau_actuel
    FROM   CLIENT         cl
    JOIN   NIVEAU_FIDELITE nf ON nf.id_niveau = cl.id_niveau
)
SELECT pa.client, pa.points_fidelite, pa.niveau_actuel,
       CASE
           WHEN pa.points_fidelite >= 700 AND pa.niveau_actuel <> 'Platine' THEN 'Platine'
           WHEN pa.points_fidelite >= 300 AND pa.niveau_actuel = 'Argent'   THEN 'Or'
           WHEN pa.points_fidelite >= 100 AND pa.niveau_actuel = 'Bronze'   THEN 'Argent'
           ELSE 'OK — Niveau correct'
       END AS niveau_cible
FROM   points_actuels pa
WHERE  (pa.points_fidelite >= 700 AND pa.niveau_actuel <> 'Platine')
    OR (pa.points_fidelite >= 300 AND pa.niveau_actuel = 'Argent')
    OR (pa.points_fidelite >= 100 AND pa.niveau_actuel = 'Bronze')
ORDER BY pa.points_fidelite DESC;
SELECT s.nom AS salon,
       EXTRACT(HOUR FROM c.date_heure) AS heure,
       COUNT(c.id_commande)            AS nb_commandes,
       SUM(c.montant_total)            AS ca_creneau
FROM   COMMANDE c
JOIN   SALON    s ON s.id_salon = c.id_salon
WHERE  c.statut = 'payee'
GROUP BY s.nom, EXTRACT(HOUR FROM c.date_heure)
HAVING COUNT(c.id_commande) >= 1
ORDER BY s.nom, nb_commandes DESC;
SELECT s.nom AS salon, s.ville, i.nom AS ingredient,
       i.unite_mesure, st.quantite_disponible, st.seuil_alerte,
       ROUND((st.quantite_disponible / NULLIF(st.seuil_alerte, 0)) * 100, 1)
           AS pct_seuil,
       CASE
           WHEN st.quantite_disponible = 0 THEN 'RUPTURE TOTALE'
           WHEN st.quantite_disponible <= st.seuil_alerte * 0.5 THEN 'CRITIQUE'
           ELSE 'ALERTE'
       END AS niveau_alerte
FROM   STOCK      st
JOIN   SALON      s ON s.id_salon      = st.id_salon
JOIN   INGREDIENT i ON i.id_ingredient = st.id_ingredient
WHERE  st.quantite_disponible <= st.seuil_alerte
ORDER BY pct_seuil;
SELECT id_salon, nom, ville, statut
FROM   SALON
WHERE  id_salon NOT IN (
    SELECT DISTINCT id_salon FROM COMMANDE WHERE statut = 'en_cours'
)
ORDER BY nom;
SELECT s.nom AS salon, p.nom AS produit,
       i.nom AS ingredient, r.quantite_necessaire, i.unite_mesure,
       COALESCE(st.quantite_disponible, 0) AS stock_dispo,
       CASE
           WHEN COALESCE(st.quantite_disponible, 0) >= r.quantite_necessaire
           THEN 'OK'
           ELSE 'INSUFFISANT'
       END AS disponibilite
FROM   RECETTE    r
JOIN   PRODUIT    p  ON p.id_produit    = r.id_produit    AND p.statut = 'disponible'
JOIN   INGREDIENT i  ON i.id_ingredient = r.id_ingredient
JOIN   SALON      s  ON s.statut        = 'actif'
LEFT JOIN STOCK   st ON st.id_salon     = s.id_salon
                    AND st.id_ingredient = r.id_ingredient
ORDER BY s.nom, p.nom, i.nom;
SELECT
    (SELECT COUNT(*) FROM SALON   WHERE statut = 'actif')    AS salons_actifs,
    (SELECT COUNT(*) FROM EMPLOYE WHERE statut = 'actif')    AS employes_actifs,
    (SELECT COUNT(*) FROM CLIENT)                            AS nb_clients,
    (SELECT SUM(montant_total) FROM COMMANDE
     WHERE statut = 'payee'
       AND EXTRACT(MONTH FROM date_heure) = EXTRACT(MONTH FROM SYSDATE))
                                                             AS ca_mois_courant,
    (SELECT COUNT(*) FROM COMMANDE
     WHERE statut = 'annulee'
       AND EXTRACT(MONTH FROM date_heure) = EXTRACT(MONTH FROM SYSDATE))
                                                             AS commandes_annulees_mois,
    (SELECT COUNT(*) FROM STOCK
     WHERE quantite_disponible <= seuil_alerte)              AS alertes_stock_actives,
    (SELECT COUNT(*) FROM PRODUIT WHERE statut = 'disponible') AS produits_menu
FROM   DUAL;