# FoodDelivery – PST 2026–2027

Aplicație de livrare de mâncare bazată pe microservicii Spring Boot (proiect la Proiect de Software pentru Telecomunicații, UNITBV).

**Echipa:** Batrineanu Tudor-Mihai, Alecu Cosmin, Boghici Camelia

## Structura

```
db/schema.sql                    structura bazei de date (MySQL)
db/seed.sql                      date de test
docs/raport_tehnic.md            raportul tehnic (proiectare + arhitectură)
docs/diagrame/*.puml + *.png     diagrama de clase, use case, arhitectură (PlantUML + imagini)
```

## Baza de date

```bash
mysql -u root -p < db/schema.sql
mysql -u root -p < db/seed.sql
```

## Diagrame

### Baza de date
![Structura bazei de date](docs/diagrame/baza_de_date.png)

### Arhitectura sistemului
![Arhitectura sistemului](docs/diagrame/arhitectura.png)

### Diagrama de clase
![Diagrama de clase](docs/diagrame/class_diagram.png)

### Diagrama use case
![Diagrama use case](docs/diagrame/use_case_diagram.png)
