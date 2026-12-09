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
