---
titre: Retour d'expérience : Le critère de Pareto
resume: Analyse lexicométrique du choix d'un mot dans un corpus d'articles scientifiques 
partie: Retour d'expérience
---
  
# Retour d'expérience : Le critère de Pareto
format: slide

## Question de recherche

::: incremental
Deux termes sont «concurrents» pour nommer le critère de Pareto : 
- Optimalité au sens de Pareto
- Efficacité au sens de Pareto
:::

---
## Question de recherche

Est-ce que l'un a remplacé l'autre ? Est-ce lié à une école de pensée ?

::: note 
"In the Anglo-Saxon literature, the theory of maximum efficiency is designated by the expression ‘theory of optimum allocation of resources'. (…) The emotional content of the term ‘optimum' suggests that under certain conditions, the allocation of resources can be considered optimum, when there exist no intrinsic optimum on which, from an ethical point of view, various individuals or public authorities can find a unanimous agreement." (Allais, 1967, p. 29)
:::

::: usage
"Une organisation est dite optimale, ou efficiente, au sens de Pareto dès lors que toute réorganisation qui augmenterait l'utilité d'un individu diminuerait nécessairement celles des autres."» (Gould et Ferguson, 1982, p. 520)
:::

---
  
## Enjeux techniques autour de la collecte de données

::: incremental
- Identification pour accéder au site
- Détecteur de robots
- Données parfois mal renseignées
  - Données incomplètes
  - Données à plusieurs endroits différents
- Articles scientifiques sous de nombreux formats : Html, PDF, PDF image
:::

pareto_econlit.png

---

## Une récupération en 2012

::: incremental
- Trois mois d'extraction
- 10.000 articles extrait
- Blocage temporaire du site web pour toute l'université...
- Plusieurs milliers de fichier PDF à lire par OCR
:::

---

## Extrait des données récoltées

| ID | Année | Premier auteur | Titre de l'article | Titre du journal | Pareto-Optimalité | Pareto-Efficacité
|---|---|---|---|---|---|---|
1 | 2011 | Banks, Gary | Economics, Economists and Public Policy in Australia | Agenda: A Journal of Policy Analysis & Reform | 0 | 0
2 | 2011 | Williamson, Stephen D. | A Defence of Contemporary Economics | Agenda: A Journal of Policy Analysis & Reform | 0 | 6
4 | 2011 | Gibson, Mark J. | The Decision to Import | American Journal of Agricultural Economics | 0 | 1
6 | 2011 | Panova, Elena | Electoral Endorsements and Campaign Contributions. | B.E. Journal of Economic Analysis & Policy | 0 | 0
7 | 2011 | Kendall, Todd D. | The Economics of the Long Tail | B.E. Journal of Economic Analysis & Policy | 0 | 0
8 | 2011 | Postl, Peter | Strategy-Proof Compromises. | B.E. Journal of Theoretical Economics | 0 | 1

---
## Disponibilité des tarifs et des trains, selon le jour de réservation

![Évolution temporelle de l'utilisation de la Pareto-optimalité et de la Pareto-efficacité](images/pareto_entonoir.png "Évolution temporelle de l'utilisation de la Pareto-optimalité et de la Pareto-efficacité")

---
## Source
  
::: note
Pareto-Optimality or Pareto-Efficiency: Same Concept, Different Names? An Analysis Over a Century of Economic Literature (Berthonnet et Delclite, Book Series: Research in the History of Economic Thought and Methodology, volume 32, 2014)
:::

