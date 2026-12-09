---
titre: Les mots des chaînes d’info
resume: Analyse lexicométrique des thématiques des chaînes d’info 
partie: Retour d'expérience
---
  
# Retour d'expérience : Les prix des billets SNCF
format: slide

## Réflexion initiale

::: incremental
Débat médiatique actuel sur le positionnement idéologique de France Info
Complément d’enquête contesté sur le pluralisme à CNEWS
Commision d’enquête sur la neutralité de l’audiovisuel public
:::

---

## Réflexion initiale

::: incremental
Est-il possible d’analyser automatiquement et quantitativement les émissions de ces chaînes ?
Proposition de RSF : analyse des bandeaux
Projet actuel personnel : analyse des scripts des émissions
:::

---
  
## Enjeux techniques autour de la collecte de données

::: incremental
- Obtenir des vidéos : Youtube
- Détecteur de robots, mais API Youtube
- Scripts des émissions accessibles avec les sous-titres automatiques
  - Textes avec erreurs
  - Corrections automatiques difficiles
- Biais de couverture dans l'analyse possible
  - Seulement les émissions diffusées
  - Seulement les playlists proposées
:::

---

## Une récupération en 2025

::: incremental
- Trains en période de vacances
- Deux ordinateurs et cinq navigateurs en parallèle
- Récupération des prix durant trois mois, six fois par jour
- Réécriture du code d'extraction durant la récupération
:::

---


![Classification des vidéos](images/lexico_chaine.png "Classification des vidéos"){width=60%}

::: note
Code pour le scraping et pour l’analyse lexicométrique : https://github.com/tdelc/lexico
:::

---

![Classification des émissions](images/lexico_emission.png "Classification des émissions"){width=60%}

::: note
Pour aller plus loin : https://blogs.mediapart.fr/thomas-delclite/blog/281225/ce-que-disent-les-mots-des-chaines-d-info
:::

