---
titre: Créer sa propre base
resume: Construire un tableau exploitable à partir d'un questionnaire, et protéger les personnes qui ont répondu.
partie: Collecter des données
---

# Votre collectif collecte
format: slide

::: centre
Personne ne compte ce qui vous intéresse. **Vous allez donc le faire vous-mêmes.**
:::

Notre exemple, inventé : un collectif de locataires fait du porte-à-porte dans trois bâtiments. Il veut savoir combien de logements ont des moisissures, et si les habitant·es ont de l'asthme.

---

## Avant la première question

::: incremental
- **Quelle phrase voulez-vous pouvoir écrire à la fin ?** « Sur 120 logements visités, … ont des moisissures. »
- **De quelles colonnes cette phrase a-t-elle besoin ?** Le bâtiment, les moisissures, l'asthme.
- **Et les autres colonnes ?** Si vous ne savez pas à quoi une question va servir, ne la posez pas.
:::

---

## La forme du tableau

::: incremental
- **Une ligne = une unité**, toujours la même. Ici, une personne interrogée par logement.
- **Une colonne = une information.** « B, 3e étage, 2 enfants » dans une seule case, c'est trois colonnes.
- **Une case = une valeur**, choisie dans une liste fixée à l'avance.
- **Pas de sens caché** : ni couleur, ni cellules fusionnées, ni total au milieu des lignes. R ne les comprendra pas.
:::

---

## Le dictionnaire s'écrit avant la collecte

| Colonne | Question | Valeurs |
|---|---|---|
| `BATIMENT` | Quel bâtiment ? | BAT_A, BAT_B, BAT_C |
| `AGE` | Quel âge avez-vous ? | en années |
| `NB_PERSONNES` | Combien de personnes vivent ici ? | 1, 2, 3… |
| `MOISISSURES` | Y a-t-il des moisissures visibles ? | 1 = oui, 0 = non, 9 = ne sait pas ou ne répond pas |
| `ASTHME` | Avez-vous de l'asthme ? | 1 = oui, 0 = non, 9 = ne répond pas |

C'est le même objet que le dictionnaire de l'INSEE. Cette fois, c'est à vous de l'écrire.

# Sans liste de réponses

Trois bénévoles ont rempli le même tableau, sans se mettre d'accord.

```r
BROUILLON <- tibble(
  LOGEMENT    = c("B12", "B 12", "bat. B", "C3", "A07", "A7", "B4", "C11"),
  MOISISSURES = c("oui", "Oui", "OUI !!", "un peu", "non", "salle de bain", "sais pas", "oui")
)

BROUILLON |> count(MOISISSURES)
```

::: note
**Lecture :** huit logements, sept réponses différentes. « oui » et « Oui » sont deux valeurs distinctes pour R. Et « B12 » et « B 12 », est-ce le même logement, visité deux fois ?
:::

On peut réparer une majuscule. Mais « un peu », est-ce oui ou non ? Il aurait fallu en décider avant.

::: usage
**Testez sur cinq personnes** avant de lancer la collecte. Dans un tableur, une liste déroulante empêche les bénévoles d'inventer une réponse.
:::

::: piege
Méfiez-vous de la case « Remarques ». On y écrit vite « a peur de son propriétaire » ou « sans papiers » à côté d'un numéro d'appartement. Cette information est dangereuse, et vous n'en ferez aucun calcul.
:::

# Des personnes derrière les lignes
format: slide

## Qu'est-ce qu'une donnée personnelle ?

Toute information sur une personne **identifiée ou identifiable**.

::: incremental
- **Directement** : un nom, un téléphone, une adresse mail.
- **Indirectement** : en recoupant. « La dame de 84 ans qui vit seule au bâtiment B », tout l'immeuble sait qui c'est.
:::

Dès que votre fichier en contient, le **RGPD** s'applique, même pour une petite association, même sur papier.

---

## Les règles de base, en pratique

| Principe | Pour notre collectif |
|---|---|
| **Un but précis** | « Obtenir des travaux. » Le fichier ne servira pas à autre chose. |
| **Le minimum** | Pas de date de naissance si l'âge suffit. |
| **Une durée limitée** | Une date de suppression, fixée dès le départ. |
| **La sécurité** | Un accès réservé à celles et ceux qui en ont besoin, un mot de passe, pas de copie qui traîne dans les mails. |
| **La transparence** | Les gens savent qui collecte, pourquoi, et comment faire supprimer leurs réponses. |

---

## Certaines données sont « sensibles »

Santé, opinions politiques, religion, appartenance syndicale, origine raciale ou ethnique, vie ou orientation sexuelle…

::: centre
Les traiter est **interdit par principe**, avec des exceptions.
:::

::: incremental
- **Le consentement explicite** : la personne dit clairement oui, pour cet usage. Elle peut changer d'avis.
- **Les membres** d'une association politique, philosophique, religieuse ou syndicale : elle peut tenir leur fichier, mais pas le communiquer à l'extérieur sans leur accord.
:::

Notre collectif demande qui a de l'asthme, à des gens qui ne sont pas ses membres : il lui faut leur **consentement explicite**.

---

## Ce qu'on dit à la porte

> Nous sommes le **collectif des locataires**. Nous recensons les moisissures pour **demander des travaux** au bailleur. Une question porte sur votre santé : **vous pouvez refuser d'y répondre**.
>
> **Deux personnes** du collectif ont accès aux noms. Ils seront **supprimés le 30 juin**. Seuls des totaux seront publiés.
>
> D'ici là, vous pouvez voir, corriger ou faire supprimer vos réponses : **collectif@exemple.org**. En cas de problème, vous pouvez saisir la CNIL (en Belgique, l'APD).
>
> ☐ J'accepte que ma réponse sur ma santé soit enregistrée pour cet usage.

Laissez-en une copie écrite, et gardez la trace de l'accord. La case n'est jamais cochée d'avance. C'est une version courte : la CNIL propose un modèle complet.

# Séparer les noms et les réponses
format: slide

## Comment font les instituts

::: colonnes
### La collecte
Une équipe a les noms et les adresses. Elle contacte les personnes et relance.

|||
### L'analyse
Une autre équipe a les réponses, avec un **code** à la place du nom.
:::

En Belgique, la loi statistique réserve les données avec identifiants directs aux agents chargés de la collecte, du contrôle de qualité ou du couplage. En France, l'INSEE peut remplacer le numéro de sécurité sociale par un code chiffré pour relier deux fichiers sans y laisser d'identité.

---

## Pourquoi cette séparation ?

Coupler deux fichiers, c'est un simple `left_join()`. Il suffit d'une colonne commune.

::: incremental
- Avec le nom dans chaque fichier, n'importe qui peut relier la santé, le loyer et l'adresse d'une personne.
- Avec un code propre à l'enquête, il faut aussi la **table de correspondance**, et peu de personnes y ont accès.
- Si le fichier d'analyse fuit, les noms ne sont pas dedans.
:::

---

## La même chose à deux bénévoles

![Le fichier des contacts et le fichier des réponses sont tenus par des personnes différentes, et reliés seulement par un code](images/separer_contacts_reponses.svg){width=96%}

---

## Trois règles pour que cela marche

::: incremental
- **Un code tiré au hasard.** Ni initiales, ni numéro d'appartement : on les devine.
- **Deux fichiers, deux endroits, deux personnes.** Deux onglets du même classeur ne séparent rien.
- **Une date de destruction** pour les contacts, sauvegardes et copies comprises.
:::

::: usage
**Encore plus simple :** si vous n'avez pas besoin de recontacter les gens, ne demandez pas leur nom. Une donnée que l'on n'a pas ne peut pas fuir.
:::

# Sans les noms, est-ce anonyme ?

Voici le fichier d'analyse du collectif : 120 réponses inventées, un code, aucun nom. Tout le monde a accepté de répondre sur l'asthme.

```r
set.seed(2026)
REPONSES <- tibble(
  CODE         = sample(1000:9999, 120),
  BATIMENT     = sample(c("BAT_A", "BAT_B", "BAT_C"), 120, replace = TRUE),
  AGE          = sample(20:84, 120, replace = TRUE),
  NB_PERSONNES = sample(1:5, 120, replace = TRUE, prob = c(45, 20, 20, 10, 5)),
  MOISISSURES  = sample(c(1, 0, 9), 120, replace = TRUE, prob = c(50, 45, 5)),
  ASTHME       = sample(c(1, 0), 120, replace = TRUE, prob = c(25, 75))
)

REPONSES
```

Combien de personnes sont les seules à avoir leur bâtiment, leur âge et leur nombre de personnes dans le logement ? Pariez avant d'exécuter.

```r
REPONSES |>
  add_count(BATIMENT, AGE, NB_PERSONNES, name = "NB_PAREILS") |>
  count(NB_PAREILS)
```

::: note
**Lecture :** 100 personnes sur 120 sont **uniques**. Trois informations banales suffisent à les distinguer de toutes les autres.
:::

Un voisin sait que la dame du bâtiment B a 84 ans et vit seule. Il tombe sur le fichier.

```r
REPONSES |>
  filter(BATIMENT == "BAT_B", AGE == 84, NB_PERSONNES == 1)
```

::: piege
Une seule ligne, donc la sienne : il y a des moisissures chez elle, et elle a de l'asthme. Le fichier ne contient aucun nom, et le voisin vient pourtant d'apprendre son état de santé. **Supprimer les noms ne suffit pas à anonymiser.**
:::

# Pseudonymiser ou anonymiser
format: slide

## Deux mots, deux régimes

::: colonnes
### Pseudonymiser
On remplace le nom par un code.

On peut **retrouver** la personne, avec la table de correspondance ou en recoupant.

Le RGPD **s'applique toujours**.

|||
### Anonymiser
On transforme les données jusqu'à ce que **personne** ne puisse raisonnablement retrouver quelqu'un.

C'est **irréversible**.

Le RGPD **ne s'applique plus**.
:::

---

## Trois questions pour vérifier

- **Isoler** : peut-on repérer la ligne d'une personne ? Oui, avec notre dame de 84 ans.
- **Relier** : peut-on rapprocher ces lignes d'un autre fichier sur les mêmes personnes ?
- **Déduire** : peut-on apprendre quelque chose de presque certain sur quelqu'un ? Si toutes les personnes âgées du bâtiment C ont de l'asthme, inutile de retrouver leur ligne.

::: centre
Trois « non » : les données anonymes.

Un seul « oui » : par prudence les traiter comme personnelles.
:::

---

## Ce que cela change pour le stockage

| Fichier | Statut | Combien de temps ? |
|---|---|---|
| Contacts et codes | données personnelles | jusqu'à la fin des relances |
| Réponses détaillées, avec ou sans code | données personnelles, tant qu'on peut recouper | jusqu'à la fin de l'analyse |
| Tableaux et fichier vraiment anonymes | hors RGPD | sans limite |

::: piege
Détruire la table de correspondance ne rend pas les réponses anonymes. Notre voisin n'en a pas eu besoin.
:::

---

## Deux limites à connaître

::: incremental
- **Anonymiser est déjà un traitement** de données personnelles. Le RGPD s'applique donc jusqu'à ce que ce soit fait : il faut avoir collecté dans les règles.
- **Ce n'est pas acquis pour toujours.** Un nouveau fichier publié ailleurs peut rendre possible un recoupement qui ne l'était pas.
:::

# Rendre le fichier moins bavard

Pour qu'une personne ne soit plus unique, on **regroupe** : l'âge en tranches, le nombre de personnes en deux catégories. Puis on recompte.

```r
REGROUPE <- REPONSES |>
  mutate(
    AGE_CAT = case_when(
      AGE < 40 ~ "1_Moins de 40 ans",
      AGE < 65 ~ "2_40 à 64 ans",
      .default = "3_65 ans ou plus"
    ),
    VIT_SEUL = NB_PERSONNES == 1
  )

REGROUPE |>
  count(BATIMENT, AGE_CAT, VIT_SEUL) |>
  arrange(n)
```

::: note
**Lecture :** il ne reste plus aucune personne seule dans son cas, mais certains groupes ne comptent que 2, 3 ou 4 personnes. Deux personnes âgées vivent seules au bâtiment C : chacune peut reconnaître l'autre.
:::

Il faut donc renoncer à une information. Ici, retirons le bâtiment.

```r
A_CONSERVER <- REGROUPE |>
  select(AGE_CAT, VIT_SEUL, MOISISSURES, ASTHME) |>
  slice_sample(prop = 1)   # mélange les lignes

A_CONSERVER |>
  count(AGE_CAT, VIT_SEUL) |>
  arrange(n)
```

::: note
**Lecture :** le plus petit groupe compte 12 personnes, dont 5 ont de l'asthme. Notre voisin peut ranger la dame dans ce groupe, sans savoir si elle fait partie des 5. Tant que le fichier détaillé existe, le collectif peut encore recouper : il traite donc aussi celui-ci comme un fichier personnel, jusqu'à la destruction des autres.
:::

::: usage
**On perd de la précision pour protéger les gens.** C'est un choix : pour négocier bâtiment par bâtiment, gardez `BATIMENT` et retirez l'âge. Décidez-le d'après la phrase que vous voulez écrire.
:::

# Publier sans trahir

Un tableau aussi peut trahir. Regardez les petites cases.

```r
REPONSES |>
  count(BATIMENT, MOISISSURES, ASTHME) |>
  arrange(n)
```

::: piege
Au bâtiment A, une seule personne n'a pas su ou pas voulu répondre sur les moisissures (code 9), et elle a de l'asthme. L'enquêtrice, ou un voisin présent ce jour-là, sait de qui il s'agit.
:::

Les instituts fixent un effectif minimal par case. Selon la source, l'INSEE demande par exemple au moins 5 personnes (certaines données sur les salaires) ou 11 (données fiscales). Choisissez votre seuil **avant** de voir les résultats, et regroupez les cases trop petites.

::: usage
**À vous !** Construisez le tableau que le collectif pourra montrer au bailleur : par bâtiment, le nombre de réponses et la part de logements avec moisissures. Attention au code 9.
:::

::: note cache Réponse
```
REPONSES |>
  filter(MOISISSURES != 9) |>
  group_by(BATIMENT) |>
  summarise(NB = n(),
            NB_MOISISSURES = sum(MOISISSURES),
            PART = 100 * mean(MOISISSURES))
```
49 % au bâtiment A (17 sur 35), 45 % au B (22 sur 49) et 45 % au C (14 sur 31). Les cinq personnes codées 9 sont retirées : sans ce filtre, R aurait fait la moyenne avec des 9. Et l'asthme n'apparaît pas, puisque le bailleur n'a pas besoin de le savoir.
:::

# Avant de frapper à la première porte

::: etape
1. La **phrase** que nous voulons écrire, et les colonnes qu'elle demande.
2. Le **dictionnaire**, testé sur cinq personnes.
3. Avons-nous besoin des **noms** ? Si oui, qui les garde, et où ?
4. Y a-t-il des **données sensibles** ? Comment recueillons-nous l'accord ?
5. Le **texte** à dire et à laisser aux personnes.
6. La **date** de destruction des contacts et des réponses détaillées.
7. Ce que nous **gardons** et publions, et l'effectif minimal par case.
:::

Rangez ces réponses dans un document d'une page. Il vous servira aussi de base pour le **registre** des fichiers que le RGPD demande de tenir.

::: usage
**À vous !** Votre association veut savoir combien de ses bénévoles ont renoncé à des soins faute d'argent. Écrivez la phrase finale, puis le dictionnaire, en trois colonnes au maximum. Avez-vous besoin des noms ?
:::

::: note cache Une proposition
« Sur 80 bénévoles, … ont renoncé à des soins au cours des 12 derniers mois. » Une seule colonne est indispensable : `RENONCEMENT` (1 = oui, 0 = non, 9 = ne répond pas). Une tranche d'âge et l'ancienneté peuvent aider, mais chaque colonne ajoutée rend les gens plus reconnaissables.

Pas besoin des noms : des bulletins papier dans une urne suffisent. Avec un formulaire en ligne, vérifiez qu'il n'enregistre ni le compte, ni l'adresse mail, ni l'adresse IP.
:::

# Pour aller plus loin

Cette leçon donne des principes, pas un avis juridique. Pour un fichier sensible ou de grande taille, demandez conseil à la CNIL ou à l'APD avant de commencer.

::: usage
**Les règles :** [RGPD, chapitre II](https://www.cnil.fr/fr/reglement-europeen-protection-donnees/chapitre2) (articles 5 et 9) ; CNIL, [guide pour les associations](https://www.cnil.fr/sites/default/files/atoms/files/cnil-guide_association.pdf), [exemples de formulaires](https://www.cnil.fr/fr/exemples-de-formulaire-de-collecte-de-donnees-caractere-personnel) et [recommandation sur la mesure de la diversité](https://www.cnil.fr/sites/default/files/2025-06/recommandation_mesure_de_la_diversite_au_travail.pdf), utile pour toute enquête anonyme ; APD, [le registre](https://www.autoriteprotectiondonnees.be/professionnel/rgpd-/registre-des-activites-de-traitement/quelles-sont-les-exceptions-).

**L'anonymisation :** CNIL, [anonymisation et pseudonymisation](https://www.cnil.fr/fr/recherche-scientifique-hors-sante-enjeux-et-avantages-de-lanonymisation-et-de-la-pseudonymisation) ; CEPD, [lignes directrices 02/2026](https://www.edpb.europa.eu/documents/guideline/guidelines-022026-on-anonymisation_en) (en anglais, version soumise à consultation).

**Les instituts :** APD, [avis 115/2023](https://www.autoriteprotectiondonnees.be/publications/avis-n-115-2023.pdf) sur l'institut belge de statistique ; INSEE, [le code statistique non signifiant](https://www.insee.fr/fr/information/7635825) et [le secret statistique](https://www.insee.fr/fr/information/1300624).
:::
