---
titre: Le cadre juridique et les bonnes pratiques
resume: Ce que les propriétaires de sites peuvent opposer, l'exception de fouille de textes et de données pour la recherche, le RGPD, et les règles de bonne conduite.
partie: Avant de scraper
---

# Ce que le propriétaire d'un site peut opposer
format: slide

## Quatre limites possibles

::: incremental
- **Le droit d'auteur** : extraire et reproduire un contenu sont, par principe, des droits exclusifs de son titulaire.
- **Le droit des bases de données** (directive 96/9/CE) : il protège le producteur contre l'extraction d'une partie substantielle de sa base, même si elle n'est pas originale.
- **Les conditions générales d'utilisation** : si elles interdisent le webscraping, les enfreindre est une rupture de contrat.
- **Le fichier robots.txt** : une simple instruction aux robots, sans valeur légale propre, mais qui renforce une interdiction des CGU.
:::

::: notes
Le point est fait sur le droit français et européen, sans être juriste. Le cadre a beaucoup évolué ces dernières années.
:::

---

## L'exception pour la recherche

La directive (UE) 2019/790 crée une exception obligatoire de **fouille de textes et de données** (TDM). Son **article 3** vise la recherche scientifique.

::: incremental
- Pensée pour l'entraînement de l'intelligence artificielle, elle vaut pour **tout projet de recherche** qui extrait des données ;
- l'**article 7** rend « non exécutoire » toute clause contractuelle contraire ;
- pour un organisme de recherche, les quatre limites précédentes sont donc **neutralisées**…
- … à condition que l'**accès** au contenu soit **licite** : avoir le droit de le voir, sans contourner de protection technique.
:::

---

## Le texte de l'article 3

![Article 3 de la directive (UE) 2019/790](images/directive_article3.png "Directive (UE) 2019/790 sur le droit d'auteur et les droits voisins dans le marché unique numérique, article 3")

# Les données personnelles : le RGPD s'applique

::: piege
**Une idée fausse très répandue** : les données personnelles visibles sur un site public (réseau social, forum) ne seraient plus protégées. C'est **inexact**.
:::

Le RGPD s'applique à toute information relative à une personne physique identifiée ou identifiable. Le webscraping est un **traitement** de ces données : celui qui collecte en devient **responsable** et doit respecter toutes les obligations du règlement, en particulier la **minimisation** (ne collecter que le nécessaire) et la protection des données. L'autorité de protection des données peut sanctionner un manquement, même dans le cadre d'une recherche.

**En résumé :** pour la recherche scientifique, le webscraping est en principe autorisé et même encouragé par le droit européen, dès lors que l'accès initial est licite. Mais cette autorisation n'est pas une immunité : les exigences du RGPD s'ajoutent, elles ne disparaissent pas.

# Les bonnes pratiques

::: etape
1. **Ménager les serveurs.** Espacez vos requêtes (une pause entre deux pages), préférez les heures creuses, et utilisez l'API quand elle existe.
2. **Gérer les données avec éthique.** Évitez de collecter des données personnelles sans consentement, anonymisez ce qui pourrait identifier une personne. Le plus souvent, diffusez vos **résultats** et gardez pour vous les données collectées.
3. **Créditer les sources.** Citez les sites dont viennent vos données, et réfléchissez à l'usage qui pourra en être fait.
:::

::: note
Dans les leçons qui suivent, chaque lecture d'une page sera suivie d'une pause, `Sys.sleep()`. Dans l'atelier, cette pause ne fait pas attendre (les pages sont des copies), mais **gardez-la** dans vos scripts : sur un vrai site, elle évite de le surcharger et d'être bloqué.
:::
