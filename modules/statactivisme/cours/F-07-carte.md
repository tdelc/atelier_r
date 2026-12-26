---
titre: Faire une carte
resume: Calculer un indicateur par département, le fusionner avec un fond de carte, choisir ses classes et dire ce que la carte ne montre pas.
partie: Mettre en forme une statistique
---

# Pourquoi une carte ?

Une carte parle tout de suite : chacun y cherche son département. C'est un bon support pour intéresser la presse locale ou un·e élu·e. Elle est aussi facile à mal interpréter, nous y reviendrons.

::: etape
Une carte se fabrique en trois temps :

1. **Calculer** l'indicateur par département.
2. **Fusionner** ce tableau avec un fond de carte.
3. **Dessiner**, une couleur par valeur.
:::

Notre question : **où le double nom est-il le plus répandu ?**

# Le fond de carte

Dans l'atelier, la table `CARTE_DEP` contient les contours des départements.

```r
CARTE_DEP
```

Chaque ligne est un **point du contour** : une longitude, une latitude, le code du département. `geom_polygon()` relie ces points pour former une surface.

```r
ggplot(CARTE_DEP, aes(x = long, y = lat, group = groupe)) +
  geom_polygon(fill = "white", colour = "grey40") +
  coord_quickmap() +
  theme_void()
```

::: usage
- **`group = groupe`** sépare les morceaux : sans lui, ggplot2 relierait tous les départements d'un seul trait.
- **`coord_quickmap()`** garde les proportions de la France.
- **`theme_void()`** retire les axes et la grille.
:::

# 1. Calculer l'indicateur

```r
DEP <- db_orignom |>
  group_by(DEPNAIS) |>
  summarise(NB = n(),
            PCT = 100 * mean(NOM %in% c("Père-Mère", "Mère-Père")))

DEP |> arrange(desc(PCT))
summary(DEP$PCT)
```

::: note
**Lecture :** 22,8 % des enfants nés en 2021 dans les Pyrénées-Atlantiques (`64`) portent les noms de leurs deux parents. La moitié des départements sont entre 11 % et 15 %.
:::

::: piege
**Pourquoi pas la part d'enfants « sans reconnaissance enregistrée » ?** Nous avons vu que cette variable dépend de la façon dont chaque territoire enregistre les reconnaissances. La carte montrerait des pratiques administratives, et tout le monde y lirait des comportements. Un indicateur douteux ne se cartographie pas.
:::

# 2. Fusionner avec left_join()

Les deux tables partagent une information : le code du département, appelé `code_insee` dans l'une et `DEPNAIS` dans l'autre. On s'en sert comme **clé**.

```r
CARTE <- CARTE_DEP |>
  left_join(DEP, by = c("code_insee" = "DEPNAIS"))

CARTE |> select(code_insee, nom, long, lat, PCT)
```

::: usage
**`left_join(TABLE, by = ...)`** garde toutes les lignes de la table de gauche, et y ajoute les colonnes de la table de droite quand la clé correspond.
:::

Vérifions aussi ce qui n'a **pas** trouvé sa place sur la carte :

```r
DEP |> filter(!DEPNAIS %in% CARTE_DEP$code_insee)
```

::: piege
**Les cinq départements d'outre-mer ne sont pas dans ce fond de carte.** Ils disparaissent sans message d'erreur, avec 40 000 naissances. L'oubli est courant, et il n'est pas neutre. Au minimum, donnez leurs chiffres sous la carte.
:::

# 3. Dessiner

```r
ggplot(CARTE, aes(x = long, y = lat, group = groupe, fill = PCT)) +
  geom_polygon(colour = "white", linewidth = 0.2) +
  coord_quickmap() +
  scale_fill_distiller(palette = "Purples", direction = 1) +
  theme_void()
```

Avec un dégradé continu, on voit la tendance, mais il est difficile de dire si un département est à 14 % ou à 17 %.

# Une carte en classes

On découpe donc l'indicateur avec `cut()`, comme pour l'âge des mères.

```r
CARTE <- CARTE |>
  mutate(CLASSE = cut(PCT, breaks = c(0, 10, 13, 16, 25),
                      labels = c("Moins de 10 %", "De 10 à 13 %",
                                 "De 13 à 16 %", "Plus de 16 %")))

ggplot(CARTE, aes(x = long, y = lat, group = groupe, fill = CLASSE)) +
  geom_polygon(colour = "white", linewidth = 0.2) +
  coord_quickmap() +
  scale_fill_manual(values = c("#e6dff0", "#bfa8d9", "#8a63b8", "#4a2378")) +
  labs(title    = "Le double nom est plus fréquent dans le Sud-Ouest",
       subtitle = "Enfants nés en 2021 qui portent les noms de leurs deux parents,\npar département de naissance",
       caption  = "Outre-mer : La Réunion 13,1 % ; Martinique 8,2 % ; Guadeloupe 7,4 % ;\nGuyane 7,0 % ; Mayotte 0,3 %.\nSource : Insee, état civil 2021. Calculs : nom du collectif.",
       fill = NULL) +
  theme_void(base_size = 13) +
  theme(plot.title            = element_text(face = "bold"),
        plot.title.position   = "plot",
        plot.caption          = element_text(hjust = 0, colour = "grey40"),
        plot.caption.position = "plot")
```

::: usage
**Pour les couleurs,** une seule teinte, du clair au foncé : foncé veut dire « plus ». Un dégradé du rouge au vert dirait « mal » et « bien », et une partie du public ne distinguerait pas les deux.
:::

::: note
**Lecture :** les parts les plus élevées sont dans les Pyrénées-Atlantiques, l'Ariège, les Pyrénées-Orientales et leurs voisins. L'Espagne donne deux noms de famille aux enfants, et sa frontière est proche. C'est une **hypothèse** intéressante, et la carte ne suffit pas à la prouver : il faudrait regarder l'origine des parents.
:::

# Que veut dire un chiffre bas ?

Avec 7 ou 8 %, les Antilles et la Guyane semblent peu concernées par le double nom. Vérifions avec les autres noms.

```r
db_orignom |>
  group_by(OUTRE_MER = DEPNAIS %in% c("971", "972", "973")) |>
  summarise(NB = n(),
            DOUBLE    = 100 * mean(NOM %in% c("Père-Mère", "Mère-Père")),
            MERE_SEUL = 100 * mean(NOM_MERE_SEUL))
```

::: note
Dans ces trois départements, plus de la moitié des enfants portent le **seul** nom de leur mère. La part du double nom, calculée sur **toutes** les naissances, est donc forcément basse.
:::

::: piege
**Tout dépend de ce qui fait 100 %.** L'INSEE ne compte que les enfants reconnus par leurs deux parents, et trouve l'inverse : en 2025, 24,2 % de doubles noms en Martinique et 22,9 % en Guadeloupe, parmi les parts les plus élevées de France. Aucune des deux cartes n'est fausse. Elles ne répondent pas à la même question.
:::

::: usage
**Source :** S. El Atifi, [En 2025, 15 % des nouveau-nés portent les noms de leurs deux parents](https://www.insee.fr/fr/statistiques/9022610), *Insee Première* n° 2119, juillet 2026, figure 4.
:::

# Les bornes changent la carte

Mêmes données, autres bornes :

```r
CARTE |>
  mutate(CLASSE = cut(PCT, breaks = c(0, 18, 20, 22, 25))) |>
  ggplot(aes(x = long, y = lat, group = groupe, fill = CLASSE)) +
  geom_polygon(colour = "white", linewidth = 0.2) +
  coord_quickmap() +
  scale_fill_manual(values = c("#e6dff0", "#bfa8d9", "#8a63b8", "#4a2378")) +
  theme_void()
```

Presque toute la France est devenue pâle, et le double nom semble réservé à quelques départements.

::: etape
**Pour choisir ses bornes :**

1. Regarder d'abord `summary()` : le minimum, les quartiles, le maximum.
2. Prendre des nombres ronds, quatre ou cinq classes.
3. Vérifier que chaque classe contient plusieurs départements.
4. En essayer deux ou trois. Si le message change à chaque fois, il n'est pas solide.
:::

# Ce qu'une carte cache

::: etape
- **La surface n'est pas la population.** La Lozère, avec 430 naissances, prend beaucoup plus de place que Paris et ses 41 825 naissances. Avec 17 % de doubles noms, Paris est pourtant dans la classe la plus foncée : l'aviez-vous vu ?
- **Un effectif ne se met pas en couleur.** Une carte du **nombre** de doubles noms montrerait surtout où l'on naît beaucoup. On colore des parts.
- **Les petits effectifs bougent beaucoup.** En Lozère, dix enfants de plus changent la part de deux points.
- **C'est le lieu de naissance**, donc celui de la maternité, et pas celui du domicile.
:::

::: usage
**Une carte est-elle nécessaire ?** Si le message est « l'écart entre le premier et le dernier », un diagramme en barres avec les dix départements extrêmes le montre mieux. Gardez la carte quand la **géographie** elle-même raconte quelque chose, comme ici.
:::

# À vous !

::: usage
Un collectif de votre département vous demande un visuel. Faites un diagramme en barres qui compare la part de doubles noms dans ce département, dans deux départements voisins et dans la France entière.
:::

::: note cache Réponse
Un exemple pour le Nord (`59`), le Pas-de-Calais (`62`) et l'Aisne (`02`) :

```
FRANCE <- tibble(DEPNAIS = "France",
                 PCT = 100 * mean(db_orignom$NOM %in% c("Père-Mère", "Mère-Père")))

LOCAL <- DEP |>
  filter(DEPNAIS %in% c("59", "62", "02")) |>
  bind_rows(FRANCE)

ggplot(LOCAL, aes(x = PCT, y = fct_reorder(DEPNAIS, PCT), fill = DEPNAIS == "59")) +
  geom_col() +
  scale_fill_manual(values = c("TRUE" = "#6a3d9a", "FALSE" = "grey75")) +
  theme_minimal() +
  theme(legend.position = "none")
```

Le Nord est à 10,2 %, entre le Pas-de-Calais (9,4 %) et l'Aisne (11,0 %), et sous la moyenne nationale de 12,9 %. Il reste à remplacer les codes par des noms, et à ajouter titre, champ et source.
:::
