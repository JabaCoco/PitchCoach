# PitchCoach

Entraîneur de pitch à plusieurs voix (micro, reconnaissance vocale, aides automatiques,
effet karaoké, import .docx, bilan de séance). Application en un seul fichier HTML/CSS/JS,
sans build, sans dépendance obligatoire.

**L'entraînement fonctionne entièrement hors ligne et sans compte.** Le compte (optionnel)
ne sert qu'à sauvegarder et partager des pitchs via Supabase ; si tu ne le configures pas,
l'appli continue de fonctionner normalement (seul l'écran « Compte » affichera un message).

## Lancer en local

Le micro exige un contexte sécurisé (`https://` ou `http://localhost`) — ouvrir
`index.html` directement (`file://`) redemande la permission micro à chaque partie.

1. Installer [Node.js](https://nodejs.org/) (une seule fois).
2. Double-cliquer sur `lancer.bat` : ça lance un petit serveur local et ouvre
   `http://localhost:8123` dans le navigateur.
3. `Ctrl+C` dans la fenêtre du serveur pour arrêter.

## Déploiement (HTTPS, pour utiliser le micro sur téléphone)

Voir les étapes détaillées envoyées séparément (GitHub Pages recommandé : gratuit,
HTTPS automatique, et réutilise le dépôt git déjà initialisé ici).

Fichiers à déployer : `index.html`, `logo.png`, `manifest.webmanifest`.
`lancer.bat` et `serve.js` ne servent qu'en local et n'ont pas besoin d'être déployés
(mais les laisser dans le dépôt ne pose aucun problème).

## Compte et partage de pitchs (optionnel, Supabase)

1. Créer un projet sur [supabase.com](https://supabase.com).
2. Dans *SQL Editor*, coller et exécuter tout le contenu de `supabase.sql` (tables,
   sécurité RLS, fonctions de partage et de suppression de compte).
3. Dans *Authentication > Providers > Email*, décocher **Confirm email** (les comptes
   utilisent un pseudo transformé en e-mail technique, jamais un vrai e-mail — donc pas
   de confirmation possible). Sans e-mail réel, **il n'y a pas non plus de récupération
   de mot de passe en cas d'oubli** : le mot de passe doit être noté ailleurs par
   chaque utilisateur.
4. Dans *Project Settings > API*, copier l'**URL du projet** et la clé **`anon` / `public`**
   (jamais la clé `service_role`, qui ne doit jamais apparaître dans ce fichier).
5. Dans `index.html`, chercher le bloc `SUPABASE_URL` / `SUPABASE_ANON_KEY` (tout en
   haut du `<script>`) et coller les deux valeurs à la place des deux textes d'exemple.

## Tests à refaire après toute modification

- Séance complète **sans compte** : micro, reconnaissance, aides (3 s/3 s), karaoké,
  masquage « Afficher les autres / Afficher ma partie », import .docx, Diagnostic (D), bilan.
- Créer un compte, se déconnecter, se reconnecter.
- Enregistrer un pitch, le retrouver dans « Mes pitchs ».
- Partager un pitch (code + lien), l'ouvrir avec un 2ᵉ compte (ou sans compte via le
  lien) : le contenu se charge en lecture seule, l'entraînement fonctionne.
- Supprimer son compte : la reconnexion échoue ensuite, et le pitch + son code de
  partage n'existent plus (le lien de partage ne fonctionne plus).
