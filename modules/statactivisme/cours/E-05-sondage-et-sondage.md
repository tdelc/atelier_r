---
titre: Il y a sondage et sondage
resume: Quotas, access panels et volontaires - ce qu'ils valent, ce que cache leur marge d'erreur, et ce que peut dire votre propre questionnaire.
partie: Collecter des données
---

# Un mot, plusieurs méthodes
format: slide

```r setup
POPULATION <- db_orignom |>
  mutate(OUTRE_MER = DEPNAIS %in% c("971", "972", "973", "974", "976")) |>
  select(DEPNAIS, OUTRE_MER, AGEMERE, AGEMERE_CAT, AGEPERE,
         NATIO_MERE, SEXE, MARIAGE, NOM_MERE_TRANSMIS)

tirer_echantillon <- function(base, n, replication = 1,
                              couverture = TRUE, tirage = 1,
                              volontariat = 1, reponse = 1) {
  base |>
    filter({{ couverture }}) |>
    mutate(TIRAGE = {{ tirage }},
           POIDS  = sum(TIRAGE) / (n * TIRAGE)) |>
    filter(sample(1000, n(), replace = TRUE) <= 1000 * TIRAGE * {{ volontariat }}) |>
    slice_sample(n = n * replication) |>
    mutate(NUMERO = (row_number() - 1) %/% n + 1,
           REPOND = sample(1000, n(), replace = TRUE) <= 1000 * {{ reponse }}) |>
    select(NUMERO, REPOND, POIDS, everything(), -TIRAGE)
}
```

::: centre
« Selon un sondage réalisé auprès de 1 000 personnes… »

**Lesquelles ?**
:::

---

## Comment se fabrique un sondage d'opinion

::: incremental
1. Des personnes **s'inscrivent** d'elles-mêmes sur un site de sondages, contre des points ou des bons d'achat. C'est l'**access panel**.
2. L'institut envoie le questionnaire à une partie des inscrit·es.
3. Il s'arrête quand les **quotas** sont remplis : sexe, âge, profession, région.
4. Il **redresse** les résultats, par exemple sur le vote passé.
:::

::: centre
À aucun moment personne n'est tiré au sort dans la population.
:::

---

## Quelle probabilité, quel poids ?

::: colonnes
### Sondage aléatoire
Une personne avait une chance sur 741 d'être tirée.

Son poids est 741, **par construction**.

|||
### Access panel
Quelle chance avait une personne de s'inscrire sur ce site ?

**Personne ne le sait.** Pour beaucoup, elle est nulle.
:::

Le premier s'appuie sur le tirage. Le second s'appuie sur une hypothèse : à sexe, âge et profession identiques, les inscrit·es penseraient comme les autres.

---

## Un panel n'est pas toujours un access panel

Un **panel**, c'est un groupe que l'on interroge plusieurs fois. Tout dépend du recrutement.

::: colonnes
**On s'inscrit soi-même**

Les access panels des instituts de sondage.

|||
**On est tiré au sort**

En France, **ELIPSS**, géré par Sciences Po pour la recherche : les personnes ont été tirées au hasard, puis invitées à rejoindre le panel.
:::

Le problème n'est donc pas Internet. C'est la façon d'entrer dans l'échantillon.

# Simuler un access panel

Fabriquons un access panel. Notre hypothèse, inventée elle aussi : **6 %** des mères qui ont transmis leur nom sont inscrites, contre **4 %** des autres. Elles sont peut-être plus diplômées, ou plus intéressées par les questions de société. L'écart est petit, et l'institut l'ignore.

```r
set.seed(2021)
PANEL <- tirer_echantillon(POPULATION, n = 1000, replication = 30,
                           volontariat = if_else(NOM_MERE_TRANSMIS, 0.06, 0.04))

PANEL |>
  group_by(NUMERO) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS)) |>
  summarise(MOYENNE = mean(ESTIMATION),
            MIN = min(ESTIMATION), MAX = max(ESTIMATION))
```

::: note
**Lecture :** 26,1 % en moyenne, au lieu de 19,2 %. Aucun des 30 sondages ne s'approche de la vérité : le plus bas est à 23,2 %.
:::

# « Mais nous avons des quotas »

L'institut répondra que son échantillon est **représentatif**. Accordons-lui des quotas parfaits sur le mariage et sur l'âge. Dans notre simulation, cela revient à donner à chaque groupe son vrai poids dans la population.

```r
MARGES <- POPULATION |>
  count(MARIAGE, AGEMERE_CAT, name = "VRAI_TOTAL")

PANEL |>
  left_join(MARGES, by = c("MARIAGE", "AGEMERE_CAT")) |>
  group_by(NUMERO, MARIAGE, AGEMERE_CAT) |>
  mutate(POIDS_QUOTA = VRAI_TOTAL / n()) |>
  group_by(NUMERO) |>
  summarise(MARIEES    = 100 * weighted.mean(MARIAGE, POIDS_QUOTA),
            ESTIMATION = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS_QUOTA)) |>
  summarise(MARIEES = mean(MARIEES), ESTIMATION = mean(ESTIMATION))
```

::: note
**Lecture :** l'échantillon contient exactement la bonne part de mères mariées, 36,5 %, et la bonne répartition par âge. L'estimation passe de 26,1 % à 25,6 %. Il reste plus de 6 points d'erreur.
:::

::: piege
**« Représentatif » veut dire : représentatif sur les variables des quotas.** Un échantillon peut avoir le bon nombre de femmes, d'ouvriers et de Bretons, et se tromper sur tout le reste. Demandez toujours : représentatif **de qui**, et **sur quoi** ?
:::

# La marge d'erreur du panel

Sur ce panel, prenons un gros échantillon de 10 000 personnes et calculons la marge d'erreur habituelle.

```r
set.seed(2021)
tirer_echantillon(POPULATION, n = 10000,
                  volontariat = if_else(NOM_MERE_TRANSMIS, 0.06, 0.04)) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS)) |>
  mutate(MARGE = 1.96 * sqrt(ESTIMATION * (100 - ESTIMATION) / 10000))
```

::: note
**Lecture :** « 26,5 %, avec une marge d'erreur de 0,9 point ». Le calcul est juste, et la conclusion est fausse : la vérité est à 7 points.
:::

La marge d'erreur mesure le hasard d'un tirage. Ici, il n'y a pas eu de tirage dans la population.

::: usage
**Pourquoi la publient-ils quand même ?** En France, pour les sondages liés au débat électoral, la loi de 1977 l'impose : ils doivent indiquer leurs marges d'erreur, « le cas échéant par référence à la méthode aléatoire ». Autrement dit, la marge **qu'aurait** un échantillon aléatoire de la même taille.

**Source :** [loi du 19 juillet 1977](https://www.commission-des-sondages.fr/pdf/Loi77.pdf), article 2, site de la Commission des sondages.
:::

# Est-ce que cela se vérifie en vrai ?

En 2021, le Pew Research Center, aux États-Unis, a posé les mêmes questions à six échantillons, puis comparé les réponses à 28 chiffres déjà connus par des sources officielles.

| Recrutement | Erreur moyenne |
|---|---|
| Trois panels recrutés **au hasard** | 2,6 points |
| Trois échantillons de **volontaires en ligne** | 5,8 points |

Chez les 18-29 ans, l'erreur des échantillons de volontaires dépasse 11 points.

::: usage
**Sources :** A. Mercer et A. Lau, [Comparing Two Types of Online Survey Samples](https://www.pewresearch.org/methods/2023/09/07/comparing-two-types-of-online-survey-samples/), Pew Research Center, 2023. Pour la théorie, en français : P. Ardilly, [Peut-on se fier aux sondages empiriques ?](https://www.insee.fr/fr/information/7722109), *Courrier des statistiques*, INSEE, 2023, et le billet [Il y a sondage et sondage…](https://blog.insee.fr/il-y-a-sondage-et-sondage-2/) du blog de l'INSEE.
:::

::: note
**Un sondage empirique n'est pas forcément faux.** Il est rapide, peu coûteux, et souvent assez proche. Une enquête aléatoire avec peu de réponses peut aussi se tromper. La différence : avec un tirage au hasard, on part d'un échantillon sans biais de sélection et on sait ce que l'on corrige. Avec un access panel, il faut croire l'institut sur parole.
:::

# Six questions devant un sondage

::: etape
1. **Qui paie**, et qui a réalisé l'enquête ?
2. **Comment les personnes ont-elles été choisies** : tirage au hasard, quotas, panel en ligne, volontaires ?
3. **Combien de réponses**, et sur combien de personnes contactées ?
4. **Qui ne pouvait pas répondre** : sans Internet, sans papiers, hors métropole, en institution ?
5. **Quelle question exactement**, et dans quel ordre ?
6. **Quel redressement**, et le chiffre brut est-il accessible ?
:::

Pour les sondages électoraux français, la plupart des réponses se trouvent dans la **notice** déposée à la Commission des sondages. Mais toutes n'y sont pas, et il est souvent difficile de tester les hypothèses avec une information partielle.

# Et votre propre questionnaire ?

Votre collectif veut diffuser un questionnaire en ligne. C'est un échantillon de volontaires, avec tous les défauts que nous venons de voir. Il reste très utile, à condition de ne pas lui faire dire ce qu'il ne peut pas dire.

| À éviter | À écrire |
|---|---|
| « 72 % des étudiant·es sautent des repas. » | « Parmi les 850 étudiant·es qui ont répondu, 612 disent sauter des repas. » |
| « Un sondage le prouve. » | « Au moins 612 personnes sont dans cette situation sur ce campus. » |
| « Marge d'erreur : 3 points. » | « Le questionnaire a circulé par nos réseaux, les personnes concernées ont sans doute plus répondu. » |

::: usage
**Trois façons de le rendre plus solide :**

- **Tirer au sort**, même à petite échelle : cent personnes choisies au hasard dans une liste, et relancées, en disent souvent plus que mille clics.
- **Viser tout le monde** dans un petit groupe : tout un immeuble, toute une équipe. Vous pourrez donner le taux de réponse.
- **Reprendre mot pour mot une question** d'une enquête officielle, et comparer votre groupe au chiffre national.
:::

# À vous de sonder

::: etape
Cherchez un sondage paru cette semaine, et répondez aux six questions. Puis testez son point faible avec `tirer_echantillon()` :

1. Choisissez un indicateur de `POPULATION`, par exemple `MARIAGE`.
2. Inventez un défaut : une couverture, un volontariat ou une non-réponse.
3. Tirez 30 échantillons, et comparez la moyenne à la vraie valeur.
4. Essayez de corriger avec une autre variable. Que reste-t-il ?
:::

::: note cache Un exemple
Des volontaires plus souvent mariées, dans un panel qui ne couvre que la métropole, corrigé avec l'âge :

```
MARGES <- POPULATION |> count(AGEMERE_CAT, name = "VRAI_TOTAL")

tirer_echantillon(POPULATION, n = 1000, replication = 30,
                  couverture  = !OUTRE_MER,
                  volontariat = if_else(MARIAGE, 0.07, 0.04)) |>
  left_join(MARGES, by = "AGEMERE_CAT") |>
  group_by(NUMERO, AGEMERE_CAT) |>
  mutate(POIDS_CALE = VRAI_TOTAL / n()) |>
  group_by(NUMERO) |>
  summarise(AVANT = 100 * mean(MARIAGE),
            APRES = 100 * weighted.mean(MARIAGE, POIDS_CALE)) |>
  summarise(AVANT = mean(AVANT), APRES = mean(APRES))

100 * mean(POPULATION$MARIAGE)   # la vraie valeur
```

La vraie valeur est 36,5 %. Le panel donne 51,5 %, et le redressement sur l'âge n'y change presque rien : 50,8 %.
:::
