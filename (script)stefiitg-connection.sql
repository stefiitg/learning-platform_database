CREATE TABLE Utilizator (
    user_id   INT PRIMARY KEY,
    username  VARCHAR2(50)  NOT NULL UNIQUE,
    email     VARCHAR2(50)  NOT NULL UNIQUE,
    parola    VARCHAR2(50)  NOT NULL,
    prenume   VARCHAR2(50)  NOT NULL,
    nume      VARCHAR2(50)  NOT NULL
);

CREATE TABLE Metoda_Plata (
    metoda_id     INT PRIMARY KEY,
    tip_plata     VARCHAR2(50)  NOT NULL,
    data_adaugare DATE          NOT NULL,
    status        VARCHAR2(30)  NOT NULL
);

CREATE TABLE Comanda (
    comanda_id    INT PRIMARY KEY,
    data_plasarii DATE            NOT NULL,
    total         DECIMAL(10,2)   NOT NULL
        CONSTRAINT chk_comanda_total CHECK (total >= 0),

    user_id       INT NOT NULL,
    metoda_id     INT NOT NULL,

    CONSTRAINT fk_comanda_utilizator
        FOREIGN KEY (user_id)
        REFERENCES Utilizator(user_id),

    CONSTRAINT fk_comanda_metoda_plata
        FOREIGN KEY (metoda_id)
        REFERENCES Metoda_Plata(metoda_id)
);

CREATE TABLE Institutie (
    institutie_id   INT PRIMARY KEY,
    strada          VARCHAR2(30) NOT NULL,
    nr_strada       INT          NOT NULL,
    nume_institutie VARCHAR2(50) NOT NULL,
    oras            VARCHAR2(20) NOT NULL
);

CREATE TABLE Profesor (
    profesor_id   INT PRIMARY KEY,
    departament   VARCHAR2(50) NOT NULL,
    nr_telefon    VARCHAR2(15),
    nume          VARCHAR2(50) NOT NULL,
    prenume       VARCHAR2(50) NOT NULL,

    institutie_id INT NOT NULL,
    CONSTRAINT fk_profesor_institutie
        FOREIGN KEY (institutie_id)
        REFERENCES Institutie(institutie_id)
);

CREATE TABLE Curs (
    curs_id     INT PRIMARY KEY,
    titlu       VARCHAR2(30) NOT NULL,
    an          INT          NOT NULL,
    descriere   VARCHAR2(50),
    profil      VARCHAR2(30) NOT NULL,
    pret        DECIMAL(10,2) NOT NULL
        CONSTRAINT chk_curs_pret CHECK (pret >= 0),

    profesor_id INT NOT NULL,
    CONSTRAINT fk_curs_profesor
        FOREIGN KEY (profesor_id)
        REFERENCES Profesor(profesor_id)
);

CREATE TABLE Detalii_Comanda (
    comanda_id   INT NOT NULL,
    curs_id      INT NOT NULL,
    pret_unitar  DECIMAL(10,2) NOT NULL
        CONSTRAINT chk_detalii_pret CHECK (pret_unitar >= 0),

    CONSTRAINT pk_detalii_comanda
        PRIMARY KEY (comanda_id, curs_id),

    CONSTRAINT fk_detalii_comanda_comanda
        FOREIGN KEY (comanda_id)
        REFERENCES Comanda(comanda_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_detalii_comanda_curs
        FOREIGN KEY (curs_id)
        REFERENCES Curs(curs_id)
);

CREATE TABLE Lectie (
    lectie_id   INT PRIMARY KEY,
    titlu       VARCHAR2(30)  NOT NULL,
    descriere   VARCHAR2(50),

    curs_id     INT NOT NULL,
    CONSTRAINT fk_lectie_curs
        FOREIGN KEY (curs_id)
        REFERENCES Curs(curs_id)
);

INSERT INTO Utilizator VALUES (1, 'mariaionescu', 'maria.ionescu@gmail.com', 'pass01', 'Maria', 'Ionescu');
INSERT INTO Utilizator VALUES (2, 'andreipopescu', 'andrei.popescu@gmail.com', 'pass02', 'Andrei', 'Popescu');
INSERT INTO Utilizator VALUES (3, 'elenadumitru', 'elena.dumitru@gmail.com', 'pass03', 'Elena', 'Dumitru');
INSERT INTO Utilizator VALUES (4, 'ionutstan', 'ionut.stan@gmail.com', 'pass04', 'Ionut', 'Stan');
INSERT INTO Utilizator VALUES (5, 'alexandramarin', 'alexandra.marin@gmail.com', 'pass05', 'Alexandra', 'Marin');
INSERT INTO Utilizator VALUES (6, 'mihaitudor', 'mihai.tudor@gmail.com', 'pass06', 'Mihai', 'Tudor');
INSERT INTO Utilizator VALUES (7, 'biancapetrescu', 'bianca.petrescu@gmail.com', 'pass07', 'Bianca', 'Petrescu');
INSERT INTO Utilizator VALUES (8, 'raresvasile', 'rares.vasile@gmail.com', 'pass08', 'Rares', 'Vasile');
INSERT INTO Utilizator VALUES (9, 'darianistor', 'daria.nistor@gmail.com', 'pass09', 'Daria', 'Nistor');
INSERT INTO Utilizator VALUES (10, 'sebastianlazar', 'sebastian.lazar@gmail.com', 'pass10', 'Sebastian', 'Lazar');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (1, 'Card', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (2, 'Numerar', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (3, 'Transfer bancar', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (4, 'PayPal', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (5, 'Bitcoin', SYSDATE, 'Inactiv');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (6, 'Apple Pay', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (7, 'Google Pay', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (8, 'SMS Pay', SYSDATE, 'Inactiv');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (9, 'Revolut', SYSDATE, 'Activ');

INSERT INTO Metoda_Plata (metoda_id, tip_plata, data_adaugare, status)
VALUES (10, 'Western Union', SYSDATE, 'Inactiv');


INSERT INTO Comanda VALUES
(1, TO_DATE('2024 12 01', 'YYYY MM DD'), 450.00, 1, 1);

INSERT INTO Comanda VALUES
(2, TO_DATE('2024 11 15', 'YYYY MM DD'), 299.99, 2, 3);

INSERT INTO Comanda VALUES
(3, TO_DATE('2024 10 20', 'YYYY MM DD'), 120.50, 3, 6);

INSERT INTO Comanda VALUES
(4, TO_DATE('2024 09 05', 'YYYY MM DD'), 800.00, 4, 2);

INSERT INTO Comanda VALUES
(5, TO_DATE('2024 08 18', 'YYYY MM DD'), 150.00, 5, 7);

INSERT INTO Comanda VALUES
(6, TO_DATE('2024 07 30', 'YYYY MM DD'), 999.99, 6, 9);

INSERT INTO Comanda VALUES
(7, TO_DATE('2024 06 12', 'YYYY MM DD'), 75.00, 7, 1);

INSERT INTO Comanda VALUES
(8, TO_DATE('2024 05 03', 'YYYY MM DD'), 560.40, 8, 4);

INSERT INTO Comanda VALUES
(9, TO_DATE('2024 04 22', 'YYYY MM DD'), 230.00, 9, 6);

INSERT INTO Comanda VALUES
(10, TO_DATE('2024 03 10', 'YYYY MM DD'), 410.75, 10, 2);

INSERT INTO Institutie VALUES
(1, 'Calea Vacaresti', 187, 'Universitatea Titu Maiorescu', 'Bucuresti');

INSERT INTO Institutie VALUES
(2, 'Strada Fabricii', 46, 'Universitatea Dimitrie Cantemir', 'Bucuresti');

INSERT INTO Institutie VALUES
(3, 'Bulevardul Decebal', 39, 'Universitatea Gheorghe Cristea', 'Bucuresti');

INSERT INTO Institutie VALUES
(4, 'Strada General Magheru', 18, 'Universitatea Spiru Haret', 'Bucuresti');

INSERT INTO Institutie VALUES
(5, 'Strada Observatorului', 34, 'Universitatea Babes-Bolyai ', 'Cluj-Napoca');

INSERT INTO Institutie VALUES
(6, 'Strada Ciresului', 12, 'Universitatea Hyperion', 'Bucuresti');

INSERT INTO Institutie VALUES
(7, 'Strada Cuza Voda', 7, 'Universitatea Romano-Americana', 'Bucuresti');

INSERT INTO Institutie VALUES
(8, 'Strada Pacurari', 11, 'Universitatea Petre Andrei', 'Iasi');

INSERT INTO Institutie VALUES
(9, 'Strada Libertatii', 5, 'Universitatea Apollonia', 'Iasi');

INSERT INTO Institutie VALUES
(10, 'Strada Dorobantilor', 45, 'Universitatea Athenaeum', 'Bucuresti');

INSERT INTO Profesor VALUES
(1, 'informatica', '0700000001', 'Georgescu', 'Alice', 1);

INSERT INTO Profesor VALUES
(2, 'matematica', '0700000002', 'Popescu', 'Andrei', 2);

INSERT INTO Profesor VALUES
(3, 'informatica', '0700000003', 'Ionescu', 'Maria', 3);

INSERT INTO Profesor VALUES
(4, 'matematica', '0700000004', 'Dumitrescu', 'Radu', 4);

INSERT INTO Profesor VALUES
(5, 'informatica', '0700000005', 'Stan', 'Elena', 5);

INSERT INTO Profesor VALUES
(6, 'matematica', '0700000006', 'Marin', 'Alexandru', 6);

INSERT INTO Profesor VALUES
(7, 'informatica', '0700000007', 'Vasilescu', 'Bianca', 7);

INSERT INTO Profesor VALUES
(8, 'matematica', '0700000008', 'Petrescu', 'Mihai', 8);

INSERT INTO Profesor VALUES
(9, 'informatica', '0700000009', 'Nistor', 'Ioana', 9);

INSERT INTO Profesor VALUES
(10, 'matematica', '0700000010', 'Lazar', 'Cristian', 10);



INSERT INTO Curs VALUES
(1, 'Baze de date', 1, 'introducerea in SQL', 'cti', 100, 1);

INSERT INTO Curs VALUES
(2, 'Programarea calculatoarelor', 1, 'bazele programarii', 'informatica', 100, 3);

INSERT INTO Curs VALUES
(3, 'POO', 2, 'programare orientata pe obiecte', 'informatica', 100, 5);

INSERT INTO Curs VALUES
(4, 'Retele', 2, 'retele de calculatoare', 'cti', 100, 7);

INSERT INTO Curs VALUES
(5, 'Informatica aplicata', 3, 'aplicatii informatice', 'informatica', 100, 9);



INSERT INTO Curs VALUES
(6, 'Matematici speciale', 2, 'integrale speciale', 'matematica', 100, 2);

INSERT INTO Curs VALUES
(7, 'Algebra diferentiala', 1, 'structuri algebrice', 'matematica', 100, 4);

INSERT INTO Curs VALUES
(8, 'Analiza matematica', 1, 'limite si integrale', 'matematica', 100, 6);

INSERT INTO Curs VALUES
(9, 'Matematica aplicata', 3, 'modele matematice', 'matematica', 100, 8);

INSERT INTO Curs VALUES
(10, 'Calcul numeric', 2, 'metode numerice', 'matematica', 100, 10);


INSERT INTO Detalii_Comanda VALUES (1, 1, 200.00);
INSERT INTO Detalii_Comanda VALUES (1, 6, 250.00);


INSERT INTO Detalii_Comanda VALUES (2, 2, 149.99);
INSERT INTO Detalii_Comanda VALUES (2, 3, 150.00);


INSERT INTO Detalii_Comanda VALUES (3, 7, 120.50);


INSERT INTO Detalii_Comanda VALUES (4, 8, 300.00);
INSERT INTO Detalii_Comanda VALUES (4, 9, 250.00);
INSERT INTO Detalii_Comanda VALUES (4, 10, 250.00);


INSERT INTO Detalii_Comanda VALUES (5, 4, 150.00);


INSERT INTO Detalii_Comanda VALUES (6, 5, 499.99);
INSERT INTO Detalii_Comanda VALUES (6, 6, 500.00);


INSERT INTO Detalii_Comanda VALUES (7, 1, 75.00);


INSERT INTO Detalii_Comanda VALUES (8, 2, 260.40);
INSERT INTO Detalii_Comanda VALUES (8, 4, 300.00);


INSERT INTO Detalii_Comanda VALUES (9, 3, 230.00);


INSERT INTO Detalii_Comanda VALUES (10, 7, 210.75);
INSERT INTO Detalii_Comanda VALUES (10, 5, 200.00);


INSERT INTO Lectie VALUES (1,  'Introducere SQL',        'Ce este SQL si cum il folosim', 1);
INSERT INTO Lectie VALUES (2,  'SELECT si WHERE',        'Filtrare date si conditii', 1);
INSERT INTO Lectie VALUES (3,  'JOIN-uri',              'Legarea tabelelor in interogari', 1);


INSERT INTO Lectie VALUES (4,  'Algoritmi de baza',      'Variabile, expresii, instructiuni', 2);
INSERT INTO Lectie VALUES (5,  'Structuri de control',   'IF, FOR, WHILE in practica', 2);
INSERT INTO Lectie VALUES (6,  'Functii',                'Parametri si valori returnate', 2);


INSERT INTO Lectie VALUES (7,  'Clase si obiecte',       'Atribute, metode, instante', 3);
INSERT INTO Lectie VALUES (8,  'Incapsulare',            'Public, private, protected', 3);
INSERT INTO Lectie VALUES (9,  'Mostenire',              'Clase derivate si polimorfism', 3);


INSERT INTO Lectie VALUES (10, 'Modele OSI si TCP/IP',   'Straturi si rolul lor', 4);
INSERT INTO Lectie VALUES (11, 'Adrese IP',              'IPv4, masca, gateway', 4);
INSERT INTO Lectie VALUES (12, 'Protocoale uzuale',      'TCP, UDP, HTTP, DNS', 4);


INSERT INTO Lectie VALUES (13, 'Instrumente software',   'Aplicatii si utilizari practice', 5);
INSERT INTO Lectie VALUES (14, 'Prelucrare date',        'Import, curatare, export', 5);
INSERT INTO Lectie VALUES (15, 'Proiect aplicativ',      'Exemplu complet de aplicatie', 5);


INSERT INTO Lectie VALUES (16, 'Gamma si Beta',          'Definitii si proprietati', 6);
INSERT INTO Lectie VALUES (17, 'Integrale improprii',    'Convergenta si tehnici', 6);
INSERT INTO Lectie VALUES (18, 'Aplicatii',              'Exemple si probleme rezolvate', 6);


INSERT INTO Lectie VALUES (19, 'Spatii vectoriale',      'Baze, dimensiune, subspatii', 7);
INSERT INTO Lectie VALUES (20, 'Forme liniare',          'Aplicatii liniare si matrici', 7);
INSERT INTO Lectie VALUES (21, 'Sisteme diferentiale',   'Modelare si rezolvare', 7);


INSERT INTO Lectie VALUES (22, 'Limite',                 'Definitii si calcul', 8);
INSERT INTO Lectie VALUES (23, 'Derivate',               'Reguli si interpretare', 8);
INSERT INTO Lectie VALUES (24, 'Integrale',              'Tehnici de integrare', 8);


INSERT INTO Lectie VALUES (25, 'Modelare',               'Probleme reale in ecuatii', 9);
INSERT INTO Lectie VALUES (26, 'Optimizare',             'Extreme si constrangeri', 9);
INSERT INTO Lectie VALUES (27, 'Metode numerice',        'Aproximari si erori', 9);


INSERT INTO Lectie VALUES (28, 'Eroare numerica',        'Rotunjire si propagare erori', 10);
INSERT INTO Lectie VALUES (29, 'Metoda bisectiei',       'Radacini pentru ecuatii', 10);
INSERT INTO Lectie VALUES (30, 'Interpolare',            'Polinoame si aproximari', 10);

commit;

