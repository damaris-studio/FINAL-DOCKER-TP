# TP final 3IW · ESGI — le projet Laravel

Code de départ de l'épreuve finale du cours **Docker — De zéro à Docker Compose**.
L'énoncé complet est distribué à part (`Epreuve_finale.pdf`).

C'est une application Laravel 12 avec authentification (Laravel Breeze, Blade) :
page d'accueil, inscription, connexion, tableau de bord et profil. Elle utilise une base
**MySQL**.

Le dépôt ne contient **aucun fichier Docker** : c'est à vous de les écrire.

## Ce qui vous est fourni

| Élément                 | Rôle                                                                                    |
| ----------------------- | --------------------------------------------------------------------------------------- |
| L'application Laravel   | À faire tourner telle quelle, sans modifier le code (sauf `welcome.blade.php`, étape 5) |
| `.env.example`          | Modèle de configuration, à dupliquer en `.env` et à compléter (étape 4)                 |
| `conf/php-fpm/www.conf` | Configuration du serveur applicatif PHP-FPM, à intégrer à votre image PHP               |

## Ce dont l'application a besoin

- PHP 8.2 ou plus, avec les extensions `pdo_mysql`, `mbstring`, `xml`, `bcmath`, `zip`, `intl`
- Composer
- Node.js 20 ou plus et npm
- MySQL 8

## Les commandes de démarrage

À exécuter, dans cet ordre, sans intervention humaine (étape 3) :

```bash
composer install
npm install && npm run build
php artisan key:generate
php artisan migrate:fresh --seed
```

Le seed crée un compte de test : `test@example.com` / `password`.

## Vérifier

- `/` : page d'accueil, avec les liens **Log in** et **Register** en haut à droite
- `/register` puis `/login` : inscription et connexion
- `/dashboard` : accessible une fois connecté

## Étape 6 : vérifier que tout tient debout

### Lancer la stack

```bash
docker compose up -d --build
docker compose ps
```

On attend que `laravel-1` soit `healthy` : il fait `composer install`, `npm run build` et les migrations avant de démarrer.

### Les deux sites

| Site    | Adresse             | Texte affiché |
| ------- | ------------------- | ------------- |
| Nginx 1 | http://localhost    | Serveur 1     |
| Nginx 2 | http://localhost:90 | Serveur 2     |

### Test des comptes

1. Sur http://localhost, cliquer sur **Register** et créer un compte (ex. `alice@test.com`), puis se déconnecter et se reconnecter avec ce compte.
2. Sur http://localhost:90, cliquer sur **Register** et créer un autre compte (ex. `bob@test.com`), puis se déconnecter et se reconnecter.
3. Vérifier dans MySQL que les deux comptes sont dans la même table :

```bash
docker compose exec db mysql -u username -psupersafepassword laravel -e "SELECT id, name, email FROM users;"
```

Résultat attendu : `alice@test.com` et `bob@test.com` sont tous les deux dans la table `users`, ce qui prouve que les deux sites utilisent la même base.

## Bonus — Mailpit, un attrape-mails

### Pourquoi ce service

L'application envoie déjà de vrais e-mails, sans qu'on touche au code : Breeze propose
**« Forgot your password? »** sur la page de connexion, qui envoie un lien de
réinitialisation. Avec la config d'origine (`MAIL_MAILER=log`), ce mail est seulement écrit
dans `storage/logs/laravel.log` : la fonctionnalité est impossible à tester depuis le navigateur.

**Mailpit** est un faux serveur SMTP : il accepte tous les mails, ne les envoie jamais
réellement à l'extérieur (aucun risque d'écrire à de vraies adresses) et les affiche dans une
interface web. Il rend testable une fonctionnalité existante de l'application.


### Ce qui a été ajouté

`docker-compose.yml` :

```yaml
mailpit:
    image: axllent/mailpit:latest
    restart: always
    ports:
        - "8025:8025"  
    networks:
        - back
```

- **Port 8025 publié** : c'est l'interface web, à ouvrir dans le navigateur.
- **Port 1025 (SMTP) non publié** : seuls les services PHP envoient des mails, par le réseau Docker.
- **Réseau `back`** : comme MySQL, Mailpit est un service « d'arrière-plan » joint uniquement par PHP.
  Nginx (réseau `front`) n'a aucune raison de le joindre.
- **Pas de `depends_on`** : Laravel ne contacte Mailpit qu'au moment d'envoyer un mail, pas au
  démarrage. Rien ne doit attendre Mailpit.

`.env` (commun aux deux sites) :

```dotenv
MAIL_MAILER=smtp
MAIL_HOST=mailpit   # nom du service, jamais une IP
MAIL_PORT=1025      # port SMTP interne de Mailpit
```

### Tester

1. Ouvrir `http://localhost/login` puis cliquer sur **Forgot your password?**
2. Saisir `test@example.com` et valider.
3. Ouvrir `http://localhost:8025` : le mail **Reset Password Notification** est arrivé.
4. Cliquer sur **Reset Password** dans le mail, choisir un nouveau mot de passe, puis se connecter
   avec ce mot de passe sur `http://localhost` **et** sur `http://localhost:90`.

Les deux sites envoient leurs mails au même Mailpit. Comme les jetons de réinitialisation sont
stockés dans la base MySQL commune, un lien demandé sur le serveur 1 marche aussi sur le serveur 2.
Si on redemande un lien pour le même compte dans les 60 secondes, Laravel le refuse
(« Please wait before retrying »), même depuis l'autre serveur.