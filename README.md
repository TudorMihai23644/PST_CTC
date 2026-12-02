# FoodDelivery – PST 2026–2027

Aplicație de livrare de mâncare bazată pe microservicii Spring Boot (proiect la Proiect de Software pentru Telecomunicații, UNITBV).

**Echipa:** Batrineanu Tudor-Mihai, Alecu Cosmin, Boghici Camelia

## Structura

```
db/schema.sql                    structura bazei de date (MySQL)
db/seed.sql                      date de test
db/genereaza_diagrama.py         diagrama bazei de date generata din MySQL
docs/raport_tehnic.md            raportul tehnic (proiectare + arhitectură)
docs/diagrame/*.puml + *.png     diagrama de clase, use case, arhitectură (PlantUML + imagini)
```

## Baza de date

```bash
mysql -u root -p < db/schema.sql
mysql -u root -p < db/seed.sql
```

Diagrama bazei de date (necesita Graphviz):

```bash
python3 db/genereaza_diagrama.py | dot -Tpng -o docs/diagrame/baza_de_date_mysql.png
```

## Diagrame

### Baza de date
![Structura bazei de date](docs/diagrame/baza_de_date_mysql.png)

### Arhitectura sistemului
![Arhitectura sistemului](docs/diagrame/arhitectura.png)

### Diagrama de clase
![Diagrama de clase](docs/diagrame/class_diagram.png)

### Diagrama use case
![Diagrama use case](docs/diagrame/use_case_diagram.png)
