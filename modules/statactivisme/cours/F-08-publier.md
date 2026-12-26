---
titre: Publier
resume: Enregistrer une image au bon format, écrire son texte alternatif, joindre les données et préparer les réponses.
partie: Mettre en forme une statistique
---

# Le visuel à publier

Reprenons notre deuxième message, le double nom, et allons jusqu'au bout : une image prête pour un réseau social, avec tout ce qui l'accompagne.

```r
STYLE <- theme_minimal(base_size = 13) +
  theme(plot.title            = element_text(face = "bold"),
        plot.title.position   = "plot",
        plot.caption          = element_text(hjust = 0, colour = "grey40"),
        plot.caption.position = "plot",
        panel.grid.minor      = element_blank(),
        legend.position       = "none")

COURBES <- tibble(
  ANNEE  = 2014:2025,
  MERE   = c( 6.5,  6.3,  6.3,  6.2,  6.2,  6.6,  6.9,  6.3,  6.6,  6.8,  6.7,  6.8),
  DOUBLE = c(10.2, 10.6, 10.9, 11.2, 11.5, 11.8, 11.9, 12.9, 13.6, 14.2, 14.6, 15.1)
) |>
  pivot_longer(cols = c(MERE, DOUBLE), names_to = "NOM", values_to = "PCT")

FIN <- COURBES |>
  filter(ANNEE == 2025) |>
  mutate(LIBELLE = c("Seul nom\nde la mère\n6,8 %", "Les deux\nnoms\n15,1 %"))

VISUEL <- ggplot(COURBES, aes(x = ANNEE, y = PCT, colour = NOM)) +
  geom_line(linewidth = 1.5) +
  geom_point(data = FIN, size = 4) +
  geom_text(data = FIN, aes(label = LIBELLE), hjust = 0, nudge_x = 0.3, lineheight = 0.9, size = 5) +
  scale_colour_manual(values = c("DOUBLE" = "#6a3d9a", "MERE" = "grey50")) +
  scale_x_continuous(breaks = c(2014, 2017, 2021, 2025), limits = c(2014, 2028.5)) +
  scale_y_continuous(limits = c(0, 20)) +
  labs(title    = "Le double nom progresse,\nle seul nom de la mère stagne",
       subtitle = "Part des enfants nés en France, selon le nom porté (en %).\nLe seul nom du père reste majoritaire : 78 % en 2025.",
       caption  = "Lecture : en 2025, 15,1 % des nouveau-nés portent les noms\nde leurs deux parents, contre 10,2 % en 2014.\nSource : Insee, état civil, Insee Première n° 2119, juillet 2026.\nNom du collectif · adresse-de-votre-site.org/methode",
       x = NULL, y = NULL) +
  STYLE +
  theme(plot.margin = margin(20, 20, 20, 20))   # un peu d'air autour

VISUEL
```

# ggsave() : choisir la taille

`ggsave()` enregistre un graphique. Elle écrit un fichier, elle ne fonctionne donc que dans RStudio.

```r norun
# Une publication verticale pour un réseau social
ggsave("double_nom_portrait.png", plot = VISUEL,
       width = 1080, height = 1350, units = "px", dpi = 150, bg = "white")

# Un rapport ou un tract imprimé : une taille en centimètres
ggsave("double_nom_rapport.pdf", plot = VISUEL,
       width = 16, height = 11, units = "cm")
```

::: usage
| Usage | Format | Fichier |
|---|---|---|
| Publication verticale (Instagram, etc.) | 1080 × 1350 pixels | `.png` |
| Publication carrée | 1080 × 1080 pixels | `.png` |
| Story | 1080 × 1920 pixels, en laissant du vide en haut et en bas | `.png` |
| Impression, affiche | en centimètres | `.pdf`, net à toutes les tailles |

Les plateformes changent souvent leurs dimensions : vérifiez avant une campagne.
:::

::: piege
**N'utilisez pas `.jpg`** pour un graphique : la compression rend les textes flous. Et évitez la capture d'écran de RStudio, dont la taille dépend de votre fenêtre.
:::

# Le texte est trop petit ?

`dpi` règle la densité : à taille égale en pixels, un `dpi` plus grand donne des **textes plus gros**. Le plus simple est d'essayer, puis d'ouvrir l'image **sur un téléphone**.

![Le visuel final au format portrait : une courbe violette qui monte de 10 à 15 % pour le double nom, une courbe grise stable autour de 6 à 7 % pour le seul nom de la mère](images/visuel_double_nom.png "Le résultat en 1080 × 1350 pixels, avec dpi = 150"){width=45%}

::: etape
**Le test du téléphone :** montrez l'image pendant cinq secondes à quelqu'un qui ne connaît pas le sujet, puis demandez-lui ce qu'il ou elle a retenu. Si la réponse n'est pas votre message, reprenez le titre.
:::

# Le texte alternatif

Les personnes aveugles ou malvoyantes entendent une description de l'image, si vous l'avez écrite. La plupart des réseaux sociaux ont un champ pour cela, au moment d'ajouter l'image.

::: etape
Un bon texte alternatif pour un graphique contient :

1. le **type** de graphique ;
2. ce qu'il **mesure** ;
3. le **résultat**, avec les chiffres importants.
:::

« Courbes de 2014 à 2025 en France. La part des nouveau-nés portant les noms de leurs deux parents passe de 10,2 % à 15,1 %. Celle des enfants portant le seul nom de leur mère reste stable, entre 6 et 7 %. »

::: note
C'est aussi un bon test pour vous : si vous n'arrivez pas à résumer le graphique en trois phrases, il en montre trop.
:::

# Le message qui accompagne l'image

L'image donne le fait, le texte peut prendre position. Par exemple :

« Depuis 2005, les parents peuvent transmettre le nom de la mère, celui du père, ou les deux. Vingt ans plus tard, 78 % des enfants portent encore le seul nom de leur père. Le double nom progresse, lentement. Sans déclaration des parents, c'est en général le nom du père qui s'applique : et si la règle par défaut devenait les deux noms ? Méthode et données : [lien] »

::: usage
Repérez les deux parties : d'abord les **faits**, vérifiables sur l'image et dans la source, puis la **revendication**, qui est la vôtre. Le lecteur doit voir où l'une s'arrête et où l'autre commence.
:::

# Joindre les données et la méthode

Pour que l'on puisse vous croire, il faut que l'on puisse vous vérifier. Mettez en ligne, à côté du visuel :

```r norun
# Les chiffres du graphique, dans un fichier qui s'ouvre avec un tableur
write_csv2(COURBES, "double_nom_donnees.csv")
```

::: etape
- les **chiffres** du graphique, en `.csv` ;
- le **script** R, avec ses commentaires ;
- une page de **méthode** : la source, la population, les définitions, les choix, les limites. C'est votre journal de bord, remis au propre.
:::

::: piege
**Publiez des tableaux de synthèse, pas vos données individuelles.** Le fichier de l'INSEE est déjà anonymisé et public. Une enquête menée par votre collectif ne l'est pas : une ligne par personne, même sans nom, peut suffire à reconnaître quelqu'un. Attention aussi aux cases de tableau qui ne comptent que quelques personnes.
:::

# Décliner selon le support

Une même analyse peut servir plusieurs fois, si on l'adapte.

| Support | Ce que l'on garde de notre analyse |
|---|---|
| **Réseau social** | le visuel, avec son texte alternatif |
| **Série de trois images** | un message par image : 86 % quand le choix existe, le double nom qui progresse, la règle par défaut |
| **Tract** | « 86 % » en très grand, une phrase, la source, un QR code vers la méthode |
| **Presse locale** | la carte, et le chiffre du département dans le message |
| **Rendez-vous avec un·e député·e** | le tableau, et une demande précise |
| **Réunion publique** | le graphique montré d'abord sans sa conclusion : « à votre avis ? » |

# Après la publication

Un visuel qui marche sera contesté. Tant mieux, vous êtes prêt·e : les réponses sont dans la leçon « Classer les effets et conclure ».

::: etape
1. **Répondre aux questions de méthode**, avec le lien. C'est souvent là que l'on convainc celles et ceux qui lisent sans intervenir.
2. **Corriger vite une erreur**, et le dire. Republiez l'image corrigée avec une mention visible, sans faire disparaître l'ancienne en silence.
3. **Dater et mettre à jour.** L'année dans le sous-titre évite qu'un vieux graphique circule comme s'il était récent.
:::

# La liste avant de publier

::: etape
**L'image**

1. Un seul message, écrit dans le titre
2. L'indicateur, la population, le lieu et l'année
3. Aucun nom de variable ni code
4. La source, l'auteur du calcul, la signature
5. Lisible sur un téléphone, et en noir et blanc

**L'honnêteté**

6. Les barres partent de zéro, la période est complète
7. La limite principale est sur l'image, ou à une phrase de l'image

**Autour**

8. Un texte alternatif
9. Un lien vers les données et la méthode
10. Une relecture par quelqu'un qui n'a pas fait le calcul
:::

# À vous de publier

::: etape
Prenez l'analyse que vous avez menée à la fin de la partie « Produire une statistique », et préparez :

1. un **tableau** de synthèse avec `gt` ;
2. un **graphique** avec un titre qui porte votre message ;
3. le **texte alternatif** et le **message** de publication ;
4. trois lignes de **méthode**.

Échangez avec quelqu'un d'autre, et passez son visuel à la liste de contrôle.
:::

::: usage
**Pas encore d'analyse ?** Faites un visuel pour chacun des deux autres messages : « Quand les parents ont le choix, 86 % des enfants portent le seul nom du père » en format carré, et « Porter le seul nom de sa mère est rarement le résultat d'un choix ». Le second est le plus difficile : quel chiffre choisissez-vous, et quelle limite faut-il écrire ?
:::
