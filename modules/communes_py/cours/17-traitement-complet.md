---
titre: Un traitement complet, de A à Z
resume: Toutes les étapes d'un traitement réel, dans l'ordre - importer, contrôler, fusionner, ajouter des variables, filtrer et regrouper, puis un tableau de synthèse et un graphique.
partie: Synthèse
fil_rouge: À partir des livraisons régionales brutes, un tableau par région et par taille de commune - la part des femmes est-elle la même dans les petites et les grandes communes ?
---

# Le besoin

On reçoit les trois **livraisons régionales** de la population (une ligne par commune et par sexe) et on doit produire un tableau : **la part des femmes, par région et par taille de commune**, avec un graphique.

Rien de nouveau dans cette leçon : chaque étape reprend une leçon précédente. Ce qui compte, c'est l'**enchaînement**, et les contrôles entre les étapes.

::: etape
1. **Importer** les fichiers ;
2. **Contrôler** ce qu'on a lu, corriger ou écarter ;
3. **Fusionner** avec la table de référence `communes` ;
4. **Traiter** : ajouter des variables ;
5. **Calculer** : filtrer, puis regrouper ;
6. **Présenter** : un tableau de synthèse et un graphique.
:::

# 1 · Importer

Trois fichiers, trois formats. Le code INS est toujours lu en **texte**.

```python
bxl = pd.read_csv("donnees/population_bruxelles_2026.csv", sep=";", dtype={"code_ins": str})
fla = pd.read_excel("donnees/population_flandre_2026.xlsx", header=2, dtype={"code_ins": str})
wal = pd.read_csv("donnees/population_wallonie_2026.txt", sep="\t", dtype={"code_ins": str})

bxl["region"], fla["region"], wal["region"] = "Bruxelles", "Flandre", "Wallonie"
livraisons = pd.concat([bxl, fla, wal], ignore_index=True)
print(len(bxl) + len(fla) + len(wal), "->", len(livraisons))
livraisons.head(3)
```

::: note
Rappel des leçons « Importer et exporter ses fichiers » et « Empiler et fusionner des tables ». Contrôle immédiat : le nombre de lignes empilées est la somme des trois fichiers.
:::

# 2 · Contrôler

Avant tout calcul, on regarde ce qu'on a lu : les types, les manquants, les doublons, les modalités, les valeurs impossibles.

```python
print(livraisons.dtypes, "\n")
print("Manquants :", livraisons.isna().sum().to_dict())
print("Doublons :", livraisons.duplicated().sum())
print("Codes mal formés :", (livraisons["code_ins"].str.len() != 5).sum())
print("Populations négatives :", (livraisons["population"] < 0).sum())
livraisons["sexe"].value_counts()
```

**Lecture :** une population manquante, un doublon, un code mal formé, une population négative et un `f` minuscule. Ce sont les anomalies de la leçon « Nettoyer une table ».

# 2 · Corriger, écarter

Ce qui est mal écrit se corrige ; ce qui manque ou est impossible s'écarte, en gardant la trace.

```python
propre = livraisons.drop_duplicates().copy()
propre["code_ins"] = propre["code_ins"].str.strip()
propre["sexe"] = propre["sexe"].str.strip().str.upper()

a_rejeter = propre["population"].isna() | (propre["population"] < 0)
rejets = propre[a_rejeter]
propre = propre[~a_rejeter].copy()
propre["population"] = propre["population"].astype(int)

print(len(livraisons), "lues ;", len(propre), "gardées ;", len(rejets), "rejetées")
rejets[["code_ins", "commune", "sexe", "population"]]
```

# 3 · Fusionner avec la table de référence

La table `communes` (la population officielle) apporte la **province** et le **total officiel** de chaque commune. Avant de fusionner : la clé est-elle unique à droite ?

```python
reference = communes[["code_ins", "province", "total"]]
print("Codes en double dans la référence :", reference["code_ins"].duplicated().sum())

fusion = propre.merge(reference, on="code_ins", how="left",
                      validate="many_to_one", indicator=True)
print(len(propre), "->", len(fusion))
fusion["_merge"].value_counts()
```

**Lecture :** une seule ligne n'est pas retrouvée dans la référence. Laquelle ?

```python
fusion[fusion["_merge"] == "left_only"][["code_ins", "commune", "sexe", "population"]]
```

::: piege
Le code « 99999 » n'existe pas : on l'écarte, en le notant. Une ligne non appariée ne doit jamais disparaître sans explication. Elle avait aussi laissé un `total` manquant, qui avait rendu la colonne décimale : `.astype(int)` la remet en entiers.
:::

```python
fusion = fusion[fusion["_merge"] == "both"].drop(columns="_merge")
fusion["total"] = fusion["total"].astype(int)
len(fusion)
```

# 4 · Traiter : une ligne par commune

Pour calculer une part de femmes, il faut les hommes et les femmes **sur la même ligne** : on passe les sexes en colonnes.

```python
par_commune = fusion.pivot_table(index=["code_ins", "commune", "region", "province", "total"],
                                 columns="sexe", values="population", aggfunc="sum")
par_commune = par_commune.reset_index()
par_commune.columns.name = None
par_commune[["H", "F"]] = par_commune[["H", "F"]].fillna(0).astype(int)
print(len(par_commune), "communes")
par_commune.head(3)
```

::: note
`total` (le chiffre officiel) est mis dans l'index : il suit chaque commune sans être recalculé. Une commune à qui il manque un sexe aurait une case vide : `fillna(0)` la remplace par 0, ce qui est vrai ici (aucune ligne livrée). Rappel de la leçon « Mettre en forme un tableau ».
:::

# 4 · Traiter : ajouter des variables

Trois nouvelles colonnes : la population livrée, la part des femmes, une classe de taille. Et un indicateur de **complétude** : la commune a-t-elle ses deux sexes, et son total correspond-il au chiffre officiel ?

```python
par_commune["livre"] = par_commune["H"] + par_commune["F"]
par_commune["part_femmes"] = (par_commune["F"] / par_commune["livre"] * 100).round(1)
par_commune["taille"] = pd.cut(par_commune["livre"],
                               bins=[0, 10000, 20000, 50000, 600000],
                               labels=["< 10 000", "10-20 000", "20-50 000", "50 000 et +"])
par_commune["complet"] = par_commune["livre"] == par_commune["total"]

print(par_commune["complet"].value_counts())
par_commune[~par_commune["complet"]][["commune", "H", "F", "livre", "total"]]
```

**Lecture :** deux communes, Daverdisse et Martelange, ont perdu une ligne au nettoyage : leur part de femmes n'a pas de sens.

# 5 · Calculer : filtrer, puis regrouper

On **filtre** les communes complètes, puis on **regroupe** par région et par taille. La part des femmes se calcule sur les **sommes** (et non en faisant la moyenne des parts de chaque commune).

```python
completes = par_commune[par_commune["complet"]]

stats = (completes
         .groupby(["region", "taille"], as_index=False, observed=True)
         .agg(communes=("commune", "count"),
              habitants=("livre", "sum"),
              femmes=("F", "sum")))
stats["part_femmes"] = (stats["femmes"] / stats["habitants"] * 100).round(2)
stats
```

::: usage
`observed=True` ne garde que les combinaisons qui existent : il n'y a aucune commune de moins de 10 000 habitants à Bruxelles.
:::

::: piege
**Moyenne des parts ou part des sommes ?** `completes["part_femmes"].mean()` donne le même poids à Herstappe (78 habitants) qu'à Anvers (565 615). Pour décrire les **habitants**, on divise la somme des femmes par la somme des habitants.
:::

# 6 · Le tableau de synthèse

Les régions en lignes, les tailles en colonnes : c'est le tableau demandé.

```python
synthese = stats.pivot_table(index="region", columns="taille", values="part_femmes",
                             observed=True)
synthese
```

On ajoute, pour chaque région, la part des femmes **toutes tailles confondues**, et un contrôle : les habitants du tableau, comparés au total officiel.

```python
ensemble = completes.groupby("region").agg(habitants=("livre", "sum"), femmes=("F", "sum"))
synthese["Ensemble"] = (ensemble["femmes"] / ensemble["habitants"] * 100).round(2)

print("Habitants couverts :", stats["habitants"].sum(), "sur", communes["total"].sum())
synthese
```

**Lecture :** dans les trois régions, les femmes sont un peu plus nombreuses que les hommes (51,0 % à Bruxelles et en Wallonie, 50,5 % en Flandre). La taille de la commune ne joue pas de la même façon partout : la part est presque constante en Flandre, plus élevée dans les communes moyennes (10 000 à 50 000 habitants) en Wallonie. Le tableau couvre tous les habitants, sauf les 3 539 des deux communes incomplètes.

# 6 · Le graphique

Un graphique se dessine à partir d'une table **longue** : `stats` convient tel quel.

```python
import seaborn as sns
import matplotlib.pyplot as plt

sns.set_theme(style="whitegrid")
sns.pointplot(data=stats, x="taille", y="part_femmes", hue="region")
plt.axhline(50, color="grey", linestyle="--")
plt.title("Part des femmes selon la taille de la commune, 1er janvier 2026")
plt.xlabel("Habitants de la commune")
plt.ylabel("Femmes (%)")
plt.show()
```

::: note
La ligne pointillée marque l'égalité (50 %). Des points reliés par des lignes conviennent ici, car les tailles sont **ordonnées** : on lit le profil de chaque région. Attention à l'échelle : l'axe vertical ne couvre qu'un point et demi de pourcentage, ce qui grossit les écarts.
:::

# Le bilan

| Étape | Outils | Le contrôle à faire |
|---|---|---|
| Importer | `read_csv`, `read_excel`, `concat` | le nombre de lignes |
| Contrôler | `dtypes`, `isna`, `duplicated`, `value_counts` | chaque anomalie repérée et comptée |
| Corriger, écarter | `str.strip`, `str.upper`, masque `~` | une table des rejets |
| Fusionner | `merge(validate=, indicator=True)` | les lignes non appariées |
| Traiter | `pivot_table`, `pd.cut`, calculs de colonnes | la complétude |
| Calculer | masque, `groupby().agg()` | les totaux couverts |
| Présenter | `pivot_table`, `sns.pointplot` | titre, unités, source |

::: piege
**Ce que le tableau ne dit pas.** Une part de femmes plus élevée dans certaines communes peut tenir à l'**âge** (les femmes vivent plus longtemps, et les personnes âgées sont nombreuses en ville), à l'attraction des villes pour les études ou l'emploi… Ce tableau décrit ; il n'explique pas.
:::
