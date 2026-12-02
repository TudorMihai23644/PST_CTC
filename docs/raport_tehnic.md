# FoodDelivery – Raport tehnic: proiectarea aplicației și arhitectura software

**Disciplina:** Proiect de Software pentru Telecomunicații, UNITBV, 2026–2027
**Echipa:** Batrineanu Tudor-Mihai, Alecu Cosmin, Boghici Camelia

---

## 1. Ce face aplicația

FoodDelivery este o aplicație de comandat mâncare. Clientul își face cont, alege un restaurant, pune produse în coș și plasează comanda. Restaurantul vede comanda, o acceptă și o pregătește. Un curier o preia și o duce la adresa clientului. Clientul poate vedea în orice moment în ce stadiu e comanda și, la final, poate lăsa o recenzie.

Backend-ul este împărțit în microservicii Spring Boot care comunică prin REST. Datele sunt ținute într-o bază MySQL. Fiecare serviciu rulează în propriul container Docker, iar totul se pornește cu Docker Compose. Testarea se face din Postman.

## 2. Modul de dezvoltare ales: Agile (Scrum)

Am ales Scrum pentru că suntem o echipă mică (3 persoane) și cerințele se mai schimbă pe parcurs, pe măsură ce vedem ce funcționează. Cu Waterfall ar fi trebuit să avem totul stabilit de la început, ceea ce nu e cazul la noi.

Cum lucrăm concret:

- **Sprinturi de o săptămână.** La finalul fiecăruia avem o parte din aplicație care merge și poate fi arătată.
- **Product backlog** ținut în GitHub Projects (sau Issues). Fiecare funcționalitate e un issue, de exemplu „plasare comandă" sau „listare restaurante".
- **Sprint planning** la începutul săptămânii: alegem din backlog ce intră în sprint și cine se ocupă.
- **Daily** scurt pe chat (WhatsApp/Discord): ce am făcut, ce urmează, unde ne-am blocat.
- **Review + retrospectivă** la final de sprint: ce a mers, ce n-a mers, ce schimbăm.
- **Git:** fiecare lucrează pe un branch separat (`feature/...`) și face Pull Request în `main`. Altcineva din echipă se uită pe PR înainte de merge.

Din DevOps păstrăm partea de automatizare: build-ul și testele rulează la fiecare push (GitHub Actions), iar imaginile Docker se construiesc la fel pe orice calculator.

## 3. Roluri și responsabilități

Fiind doar 3, fiecare are un rol de dezvoltare și unul de organizare.

| Membru | Rol suplimentar | Responsabilități tehnice |
|---|---|---|
| **Batrineanu Tudor-Mihai** | Scrum Master, Technical Lead | `order-service` (comenzi, plăți), API Gateway, Dockerfile-uri și `docker-compose.yml`, CI/CD cu GitHub Actions, review la Pull Requests |
| **Alecu Cosmin** | Product Owner | `user-service` (cont, login, adrese) și `restaurant-service` (restaurante, meniu), proiectarea bazei de date, scripturile SQL |
| **Boghici Camelia** | Project Manager | `delivery-service` (curieri, livrări), colecția de teste Postman, deploy în Cloud, documentația și rapoartele |

Pe scurt, ce înseamnă fiecare rol la noi:

- **Scrum Master**: organizează sprinturile, ține daily-ul și se asigură că nimeni nu rămâne blocat.
- **Product Owner**: decide ce funcționalități intră și în ce ordine, și ține backlog-ul la zi.
- **Technical Lead**: ia deciziile tehnice (versiuni, structura proiectului, cum comunică serviciile) și verifică codul.
- **Project Manager**: urmărește termenele, se ocupă de documentație și rapoarte și vede ca predările să fie la timp.

## 4. Structura bazei de date

Folosim **MySQL 8**. Scriptul complet este în [`db/schema.sql`](../db/schema.sql), iar câteva date de test sunt în [`db/seed.sql`](../db/seed.sql).

Am pus toate tabelele într-o singură bază (`food_delivery`), ca să fie ușor de pornit și de verificat. Totuși, fiecare serviciu are tabelele lui și nu le atinge pe ale altora. Dacă un serviciu are nevoie de date de la altul, le cere prin REST.

![Structura bazei de date](diagrame/baza_de_date_mysql.png)

Diagrama e generată direct din MySQL: am rulat `db/schema.sql`, iar scriptul [`db/genereaza_diagrama.py`](../db/genereaza_diagrama.py) citește tabelele, coloanele și cheile din `information_schema` și desenează relațiile.

### Tabele

| Tabel | Serviciu | Ce conține |
|---|---|---|
| `users` | user-service | Toți utilizatorii. Coloana `role` spune dacă e client, proprietar de restaurant, curier sau admin. |
| `addresses` | user-service | Adresele de livrare ale unui client |
| `restaurants` | restaurant-service | Restaurantele și proprietarul lor |
| `categories` | restaurant-service | Categorii de produse (Pizza, Băuturi…) |
| `menu_items` | restaurant-service | Produsele din meniu, cu prețul curent |
| `orders` | order-service | Comanda: client, restaurant, adresă, status, total |
| `order_items` | order-service | Produsele dintr-o comandă și cantitatea lor |
| `payments` | order-service | Plata unei comenzi (card sau cash) |
| `deliveries` | delivery-service | Livrarea: ce curier o face și când a fost preluată sau livrată |
| `reviews` | order-service | Nota (1–5) și comentariul clientului |

### Relații

| Relație | Tip | Cum e făcută |
|---|---|---|
| users → addresses | 1:n | `addresses.user_id` → `users.id` |
| users → restaurants | 1:n | `restaurants.owner_id` → `users.id` |
| restaurants → menu_items | 1:n | `menu_items.restaurant_id` |
| categories → menu_items | 1:n | `menu_items.category_id` |
| users → orders | 1:n | `orders.client_id` |
| restaurants → orders | 1:n | `orders.restaurant_id` |
| orders ↔ menu_items | **n:n** | prin tabelul de legătură `order_items` (cheie primară compusă `order_id, menu_item_id`) |
| orders → payments | 1:1 | `payments.order_id` cu `UNIQUE` |
| orders → deliveries | 1:1 | `deliveries.order_id` cu `UNIQUE` |
| users (curier) → deliveries | 1:n | `deliveries.courier_id` |
| orders → reviews | 1:1 | `reviews.order_id` cu `UNIQUE` |

Câteva alegeri pe care le-am făcut:

- În `order_items` salvăm `unit_price`, adică prețul de la momentul comenzii. Dacă restaurantul schimbă prețul mai târziu, comenzile vechi rămân corecte.
- Statusurile sunt `ENUM`, ca să nu poată ajunge în bază o valoare greșită.
- Am pus `CHECK` pe preț (≥ 0), cantitate (> 0) și rating (1–5).
- Parolele se salvează doar ca hash (BCrypt), niciodată în clar.

Schema e testată: `schema.sql` și `seed.sql` rulează fără erori, iar un `JOIN` pe `orders`, `order_items`, `users` și `restaurants` dă totalul corect al comenzii de test (76.00).

## 5. Arhitectura sistemului

Diagrama: [`docs/diagrame/arhitectura.puml`](diagrame/arhitectura.puml)

![Arhitectura sistemului](diagrame/arhitectura.png)

```
Client (Postman / Front-end)
          │  HTTP/REST
          ▼
   API Gateway :8080
   ├── /api/users/**        → user-service       :8081
   ├── /api/restaurants/**  → restaurant-service :8082
   ├── /api/orders/**       → order-service      :8083
   └── /api/deliveries/**   → delivery-service   :8084
                                   │
                              MySQL :3306
```

- **API Gateway** (Spring Cloud Gateway): singurul punct de intrare. Trimite fiecare cerere la serviciul potrivit, în funcție de URL.
- **user-service**: înregistrare, login (JWT), profil, adrese.
- **restaurant-service**: restaurante, categorii, meniu.
- **order-service**: coș, plasare comandă, plată, status, recenzii. Când se creează o comandă, întreabă `restaurant-service` dacă produsele există și cât costă, apoi cere `delivery-service` să creeze livrarea.
- **delivery-service**: lista de livrări disponibile, alocarea curierului, schimbarea statusului.

Fiecare serviciu e un proiect Spring Boot separat (Spring Web, Spring Data JPA, MySQL Driver), cu structura obișnuită: `controller` → `service` → `repository` → `entity`. Entitățile JPA corespund tabelelor din `schema.sql`.

**Docker:** fiecare serviciu are un `Dockerfile` (imagine bazată pe JDK 21). `docker-compose.yml` pornește gateway-ul, cele 4 servicii și MySQL într-o rețea `bridge` comună. Datele MySQL sunt ținute într-un volum, ca să nu se piardă când repornim containerele.

**Cloud:** aplicația se pune pe o mașină virtuală (IaaS, de exemplu Azure sau AWS EC2), unde rulăm același `docker compose up`.

### Exemple de endpoint-uri REST

| Metodă | URL | Ce face |
|---|---|---|
| POST | `/api/users/register` | cont nou |
| POST | `/api/users/login` | întoarce un token JWT |
| GET | `/api/restaurants` | lista restaurantelor deschise |
| GET | `/api/restaurants/{id}/menu` | meniul unui restaurant |
| POST | `/api/orders` | plasează o comandă |
| GET | `/api/orders/{id}` | status comandă |
| PATCH | `/api/orders/{id}/status` | restaurantul schimbă statusul |
| PATCH | `/api/deliveries/{id}/pickup` | curierul preia comanda |
| PATCH | `/api/deliveries/{id}/delivered` | curierul confirmă livrarea |

## 6. Diagrama de clase

Fișier: [`docs/diagrame/class_diagram.puml`](diagrame/class_diagram.puml)

![Diagrama de clase](diagrame/class_diagram.png)

Clasele sunt grupate pe microservicii și corespund tabelelor din baza de date:

- `User` are mai multe `Address` (compoziție: dacă ștergi userul, se șterg și adresele).
- `Restaurant` are mai multe `MenuItem` (compoziție), iar fiecare `MenuItem` aparține unei `Category` (agregare).
- `Order` conține unul sau mai multe `OrderItem`. Fiecare `OrderItem` trimite la un `MenuItem`.
- `Order` are exact un `Payment` și cel mult un `Delivery` și un `Review`.
- `Role` și `OrderStatus` sunt enum-uri.

## 7. Diagrama use case

Fișier: [`docs/diagrame/use_case_diagram.puml`](diagrame/use_case_diagram.puml)

![Diagrama use case](diagrame/use_case_diagram.png)

Actori:

- **Client**: caută restaurante, vede meniul, plasează comanda, plătește, urmărește statusul, anulează, lasă recenzie.
- **Proprietar restaurant**: gestionează meniul, acceptă sau refuză comenzi, marchează comanda ca gata.
- **Curier**: preia o livrare, confirmă livrarea.
- **Admin**: gestionează utilizatorii și restaurantele.

Relații:

- „Plasează comanda" **include** „Login", „Vezi meniul" și „Plătește comanda". Nu poți comanda fără ele.
- „Anulează comanda" **extinde** „Plasează comanda" și se poate face doar înainte ca restaurantul să înceapă prepararea.

## 8. Unelte

IntelliJ IDEA, JDK 21, Spring Boot 3, MySQL 8 + MySQL Workbench, Docker Desktop, Postman, Git/GitHub.
