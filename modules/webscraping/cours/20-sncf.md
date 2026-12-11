---
titre: Les prix des billets SNCF
resume: Évolution des tarifs des trains sur la période de Noël 
partie: Retour d'expérience
---
  
# Retour d'expérience : Les prix des billets SNCF
format: slide

## Réflexion initiale

La SNCF annonce mettre à disposition de nombreux billets à petit prix, mais ne communique pas sur le nombre de billets dans chaque train. 

Plus généralement, la SNCF ne communique pas sur l’ensemble des tarifs disponibles pour un train donné, empêchant de savoir si ceux-ci sont disponibles en grande ou petite quantité

---

## Réflexion initiale

À un instant T, seul un tarif est disponible par train, et cette information est accessible au public, afin de permettre l'achat d'un billet. 

Il est possible d'extraire régulièrement les tarifs afin de connaître les paliers de tarifs ainsi que le moment où chaque palier est franchi. 

Nous pouvons ainsi reconstituer une partie de la stratégie tarifaire de la SNCF et comparer nos résultats aux croyances populaires et aux déclarations de l'entreprise.

---
  
## Enjeux techniques autour de la collecte de données

::: incremental
- Demande de trajet avant l'accès au prix
- Détecteur de robots
- Affichage de publicités
- Données éphémères
:::

---

## Une récupération en 2013

::: incremental
- Trains en période de vacances
- Deux ordinateurs et cinq navigateurs en parallèle
- Récupération des prix durant trois mois, six fois par jour
- Réécriture du code d'extraction durant la récupération
:::

---

## Une récupération en 2023

::: incremental
- 503 trains entre Paris et Lille, Lyon, Strasbourg, Rennes et Marseille
- Période de noël (23/24 décembre), avec comparaison un mois plus tard
- Un seul ordinateur
- Récupération des prix durant trois mois, quatre puis une fois par jour
- Réécriture du code d'extraction durant la récupération
- Perte d'une journée de données à cause d'un chat
:::

---

## Extrait des données récoltées

| train | transport | time_recup | classe | price |
|---|---|---|---|---|
| Paris-Bordeaux-2023-12-23-12:37:00-15:08:00-1 | OUIGO | 04/10/23 03:46 | 2 | 89 |
| Paris-Bordeaux-2023-12-23-13:44:00-16:07:00-1 | OUIGO | 04/10/23 03:46 | 2 | 89 |
| Bordeaux-Paris-2023-12-24-11:58:00-14:40:00-1 | OUIGO | 04/10/23 03:47 | 2 | 25 |
| Paris-Lille-2023-12-23-17:43:00-18:44:00-1 | OUIGO | 04/10/23 03:48 | 2 | 10 |
| Lille-Paris-2023-12-24-19:38:00-20:31:00-1 | OUIGO | 04/10/23 03:48 | 2 | 10 |
| Marseille-Paris-2023-12-23-16:48:00-20:03:00-1 | OUIGO | 04/10/23 03:50 | 2 | 65 |
| Marseille-Paris-2023-12-23-17:32:00-20:52:00-1 | OUIGO | 04/10/23 03:50 | 2 | 59 |
| Marseille-Paris-2023-12-23-18:29:00-21:47:00-1 | OUIGO | 04/10/23 03:50 | 2 | 59 |
| Paris-Marseille-2023-12-24-16:49:00-20:14:00-1 | OUIGO | 04/10/23 03:50 | 2 | 69 |
| Paris-Lyon-2023-12-23-16:49:00-18:32:00-1 | OUIGO | 04/10/23 03:51 | 2 | 89 |
| Lyon-Paris-2023-12-24-18:04:00-19:47:00-1 | OUIGO | 04/10/23 03:52 | 2 | 19 |
| Strasbourg-Paris-2023-12-23-20:01:00-22:31:00-1 | OUIGO | 04/10/23 03:53 | 2 | 25 |
| Paris-Strasbourg-2023-12-24-16:16:00-19:00:00-1 | OUIGO | 04/10/23 03:54 | 2 | 35 |

---

![Graphique d'accessibilité des tarifs](images/sncf_dispo.png "Accessibilité des tarifs selon le jour de réservation. Paris -> Lyon au du départ du 23 décembre 2023"){width=60%}

---

![Graphique d'accessibilité des tarifs](images/sncf_dispo_all.png "Accessibilité des tarifs selon le jour de réservation. Départ du 23 décembre 2023"){width=50%}

::: note
Pour aller plus loin : https://blogs.mediapart.fr/tdelclite/blog/040524/analyse-de-la-politique-tarifaire-de-la-sncf
:::

