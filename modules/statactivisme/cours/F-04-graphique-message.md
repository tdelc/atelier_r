---
titre: Un graphique qui dit quelque chose
resume: Transformer un graphique correct en visuel prêt à publier - titre, couleur, étiquettes, note de lecture et source.
partie: Mettre en forme une statistique
---

# Du graphique correct au visuel

Reprenons le graphique de la leçon précédente. Il est juste, mais il ne dit rien : c'est à votre audience de trouver ce qu'il y a d'intéressant.

```r
NOMS <- db_orignom |>
  filter(FILIATION != "3_Sans reconnaissance enregistrée") |>
  count(NOM) |>
  mutate(PCT = 100 * n / sum(n))

ggplot(NOMS, aes(x = PCT, y = fct_reorder(NOM, PCT))) +
  geom_col(fill = "#6a3d9a") +
  labs(title = "Nom de famille des enfants nés en 2021",
       x = "Part des enfants (en %)", y = NULL) +
  theme_minimal()
```

Le message que nous voulons faire passer : **quand les parents ont le choix, 86 % des enfants portent le seul nom du père**. Nous allons le construire en cinq gestes.

# Geste 1 : des libellés que tout le monde comprend

« Père-Mère » est clair pour nous, après toute la partie précédente. Pas pour quelqu'un qui découvre le graphique. On en profite pour retirer « Autre », qui compte moins de 0,1 % des enfants.

```r
NOMS <- NOMS |>
  filter(NOM != "Autre") |>
  mutate(LIBELLE = case_when(
    NOM == "Père"      ~ "Seul nom du père",
    NOM == "Père-Mère" ~ "Père puis mère",
    NOM == "Mère-Père" ~ "Mère puis père",
    NOM == "Mère"      ~ "Seul nom de la mère"
  ))

NOMS
```

# Geste 2 : une couleur pour le message, du gris pour le reste

On crée une colonne VRAI / FAUX qui désigne la barre à mettre en valeur, et on choisit les deux couleurs avec `scale_fill_manual()`.

```r
ggplot(NOMS, aes(x = PCT, y = fct_reorder(LIBELLE, PCT), fill = NOM == "Père")) +
  geom_col() +
  scale_fill_manual(values = c("TRUE" = "#6a3d9a", "FALSE" = "grey75")) +
  theme_minimal()
```

::: usage
**Le gris est la couleur la plus utile.** Il garde la comparaison visible et laisse le regard aller droit au message.
:::

::: piege
**Environ une personne sur douze distingue mal certaines couleurs**, le plus souvent le rouge et le vert. Évitez de les opposer, et ne comptez jamais sur la couleur seule : ajoutez une étiquette. Le test le plus simple est d'imprimer votre graphique en noir et blanc.
:::

# Geste 3 : les chiffres sur les barres

Avec quatre barres, autant écrire les valeurs. L'axe et la grille deviennent alors inutiles.

```r
NOMS <- NOMS |>
  mutate(ETIQUETTE = percent(PCT, scale = 1, accuracy = 0.1,
                             decimal.mark = ",", suffix = " %"))

ggplot(NOMS, aes(x = PCT, y = fct_reorder(LIBELLE, PCT), fill = NOM == "Père")) +
  geom_col() +
  geom_text(aes(label = ETIQUETTE), hjust = -0.1) +
  scale_fill_manual(values = c("TRUE" = "#6a3d9a", "FALSE" = "grey75")) +
  scale_x_continuous(limits = c(0, 100)) +
  theme_minimal()
```

::: usage
- **`percent()`** transforme un nombre en texte : 86.4 devient « 86,4 % ». Elle vient du paquet `scales` : dans RStudio, ajoutez `library(scales)`. `scale = 1` signale que les valeurs sont déjà en pourcentage, et `accuracy = 0.1` demande une décimale.
- **`geom_text()`** écrit l'étiquette au bout de chaque barre. `hjust = -0.1` la décale un peu vers la droite.
:::

# Geste 4 : un titre qui dit le résultat

| Titre descriptif | Titre qui porte le message |
|---|---|
| « Nom de famille des enfants nés en 2021 » | « Quand les parents ont le choix, le nom du père l'emporte » |

Le premier annonce un sujet, le second donne la réponse. Sur un réseau social, c'est souvent la seule chose qui sera lue.

::: piege
**Le titre s'arrête où s'arrêtent les données.** « Les pères imposent leur nom » : notre base ne dit ni qui a décidé, ni s'il y a eu discussion. « Le nom du père l'emporte » décrit le résultat, sans inventer la cause.
:::

La description ne disparaît pas pour autant, elle passe dans le **sous-titre** : l'indicateur, la population, l'année. Le champ, la source et la signature vont en bas, dans `caption`.

# Geste 5 : retirer ce qui ne sert pas

Chaque élément doit aider à lire. Sinon, on l'enlève : ici l'axe horizontal, la grille et la légende. On range ces réglages dans un objet `STYLE`, que l'on pourra ajouter à tous nos graphiques.

```r
STYLE <- theme_minimal(base_size = 13) +
  theme(plot.title            = element_text(face = "bold"),
        plot.title.position   = "plot",
        plot.caption          = element_text(hjust = 0, colour = "grey40"),
        plot.caption.position = "plot",
        panel.grid.minor      = element_blank(),
        legend.position       = "none")
```

::: usage
**`theme()`** règle l'apparence. Chaque ligne désigne un élément du graphique et dit comment le dessiner : en gras (`face = "bold"`), aligné à gauche (`hjust = 0`), ou pas du tout (`element_blank()`). `base_size` fixe la taille des caractères.

Vous n'avez pas à le retenir : gardez ce bloc en haut de vos scripts.
:::

# Le résultat

```r
ggplot(NOMS, aes(x = PCT, y = fct_reorder(LIBELLE, PCT), fill = NOM == "Père")) +
  geom_col() +
  geom_text(aes(label = ETIQUETTE), hjust = -0.1, size = 4.5) +
  scale_fill_manual(values = c("TRUE" = "#6a3d9a", "FALSE" = "grey75")) +
  scale_x_continuous(limits = c(0, 100)) +
  labs(title    = "Quand les parents ont le choix, le nom du père l'emporte",
       subtitle = "Nom de famille des enfants nés en France en 2021",
       caption  = "Champ : parents mariés, ou reconnaissance du père enregistrée (619 475 naissances).\nMoins de 0,1 % d'autres cas, non affichés.\nSource : Insee, état civil 2021. Calculs : nom du collectif.",
       x = NULL, y = NULL) +
  STYLE +
  theme(panel.grid  = element_blank(),
        axis.text.x = element_blank())
```

::: note
`\n` dans un texte passe à la ligne. Sans lui, une source trop longue sort de l'image.
:::

Comparez avec le premier graphique de la leçon. Les données sont les mêmes, et le visuel peut maintenant circuler seul.

# Ajouter une note de lecture

Certains indicateurs se lisent mal du premier coup. Une phrase d'exemple évite les contresens, surtout quand on ne sait pas ce qui fait 100 %.

::: etape
**Trois questions pour la rédiger :**

1. Prendre **un** chiffre du graphique.
2. Commencer par ce qui fait 100 % : « Parmi les enfants dont… »
3. Finir par ce que compte le chiffre, sans l'interpréter.
:::

« **Lecture :** parmi les enfants nés en 2021 de parents mariés ou reconnus par leur père, 86,4 % portent le seul nom du père. »

# À vous !

::: usage
Avec les mêmes données, faites passer un autre message : **le nom de la mère est presque toujours placé en second**. Que faut-il changer ? La couleur, le titre, les barres affichées ?
:::

::: note cache Réponse
On peut garder les quatre barres et colorer « Père puis mère », ou ne garder que les trois façons de transmettre le nom de la mère, en recalculant les pourcentages parmi elles : 74 % « père puis mère », 21 % « mère puis père », 5 % « seul nom de la mère ». Dans ce cas, la population a changé, et le sous-titre doit le dire : « parmi les enfants qui portent le nom de leur mère ». Les deux sont honnêtes, le second est plus direct.
:::
