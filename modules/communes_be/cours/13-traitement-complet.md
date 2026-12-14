---
titre: Un traitement complet, de A à Z
resume: Toutes les étapes des cinq demi-journées, dans l'ordre - importer, contrôler, nettoyer, fusionner, ajouter des variables, filtrer et regrouper, puis un tableau de synthèse et un graphique.
partie: Synthèse · Un traitement de A à Z
fil_rouge: Quelles provinces sont les plus « urbaines » - quelle part de leurs habitants vit dans une commune de plus de 20 000 habitants ?
---

# Le besoin

On reçoit les trois **fichiers régionaux** de population (une ligne par commune et par sexe) et on doit produire, **par province** : le nombre de communes, la population, et la part des habitants qui vivent dans une commune de **20 000 habitants ou plus**. Avec un graphique.

Rien de nouveau dans cette leçon : chaque étape reprend une demi-journée. Ce qui compte, c'est l'**enchaînement**, et les contrôles entre les étapes.

1. **Importer** les fichiers (demi-journées 1 et 2) ;
2. **Contrôler**, puis **nettoyer** (demi-journées 2 à 4) ;
3. **Fusionner** avec la nomenclature NUTS (demi-journée 5) ;
4. **Traiter** : ajouter des variables (demi-journée 4) ;
5. **Calculer** : filtrer, puis regrouper (demi-journées 4 et 5) ;
6. **Présenter** : un tableau de synthèse et un graphique.

# 1 · Importer : une boucle sur les fichiers

Trois fichiers, trois formats : une boucle choisit la bonne fonction de lecture selon l'extension, et ajoute la région.

```python
import pandas as pd
import numpy as np

fichiers = {"Bruxelles": "donnees/population_bruxelles_2026.csv",
            "Flandre": "donnees/population_flandre_2026.xlsx",
            "Wallonie": "donnees/population_wallonie_2026.txt"}

tables = []
for region, chemin in fichiers.items():
    if chemin.endswith(".xlsx"):
        t = pd.read_excel(chemin, header=2, dtype={"code_ins": str},
                          dtype_backend="pyarrow")
    elif chemin.endswith(".txt"):
        t = pd.read_csv(chemin, sep="\t", dtype={"code_ins": str},
                        dtype_backend="pyarrow")
    else:
        t = pd.read_csv(chemin, sep=";", dtype={"code_ins": str},
                        dtype_backend="pyarrow")
    t["region"] = region
    tables.append(t)
    print(region, ":", len(t), "lignes")

brut = pd.concat(tables, ignore_index=True)
print("Total :", len(brut), "lignes")
```

# 2 · Contrôler

On **repère** sans rien modifier : les doublons, les manquants, les modalités, les codes mal formés, les valeurs impossibles.

```python
print("Doublons :", brut.duplicated().sum())
print("Population manquante :", brut["population"].isna().sum())
print("Population négative :", (brut["population"] < 0).sum())
print("Codes mal formés :", (brut["code_ins"].str.len() != 5).sum())
print("Sexes :", brut["sexe"].unique().tolist())
```

**À observer :** cinq anomalies, toutes déjà rencontrées : un doublon, une population manquante, une population négative, un code précédé d'une espace, un `f` minuscule.

# 2 · Nettoyer, en gardant la trace

Les fonctions de `outils_cours` (demi-journée 3) harmonisent le code et le sexe. Ce qui ne peut pas être corrigé est écarté, et compté.

```python
from outils_cours import harmoniser_code, harmoniser_sexe

etapes = [("lecture", len(brut))]
propre = brut.drop_duplicates().copy()
etapes.append(("sans doublon", len(propre)))

propre["code_ins"] = propre["code_ins"].map(harmoniser_code)
propre["sexe"] = propre["sexe"].map(harmoniser_sexe)

a_ecarter = (propre["population"].isna() | (propre["population"] < 0)
             | propre["sexe"].isna())
ecartees = propre[a_ecarter]
propre = propre[~a_ecarter]
etapes.append(("population valide", len(propre)))

print(ecartees[["code_ins", "commune", "sexe", "population"]])
pd.DataFrame(etapes, columns=["étape", "lignes"])
```

# 3 · Fusionner : de la commune à la province

Comme dans « Consolider et relire avec DuckDB » : les communes **en vigueur** donnent l'arrondissement (`nuts3`), dont les quatre premiers caractères donnent la province (`nuts2`).

```python
ref = pd.read_csv("referentiels/nuts_lau_2027.txt", sep="|",
                  encoding="cp1252", dtype_backend="pyarrow")
en_vigueur = ref["DT_VLDT_STOP"] == "31/12/9999"

communes_ref = (ref[(ref["CD_LVL"] == 4) & en_vigueur]
                .rename(columns={"CD_MUNTY_REFNIS": "code_ins", "CD_LVL_SUP": "nuts3"})
                [["code_ins", "nuts3"]])
provinces = (ref[(ref["CD_LVL"] == 2) & en_vigueur]
             .rename(columns={"CD_LAU": "nuts2", "TX_DESCR_FR": "province",
                              "CD_MUNTY_REFNIS": "code_province"})
             [["nuts2", "province", "code_province"]])

fusion = propre.merge(communes_ref, on="code_ins", how="left",
                      validate="many_to_one", indicator=True)
print(len(propre), "->", len(fusion))
print(fusion["_merge"].value_counts().to_dict())
fusion[fusion["_merge"] == "left_only"][["code_ins", "commune", "population"]]
```

**À observer :** même nombre de lignes avant et après : la clé est unique dans le référentiel. Une seule ligne n'est pas appariée : la commune « 99999 », qui n'existe pas. On l'écarte, en le notant.

```python
fusion = fusion[fusion["_merge"] == "both"].drop(columns="_merge")
fusion["nuts2"] = fusion["nuts3"].str.slice(0, 4)
fusion = fusion.merge(provinces, on="nuts2", how="left", validate="many_to_one")

# Bruxelles : pas de province, un nom manquant dans la nomenclature (voir « Fusion »)
bruxelles = fusion["nuts2"] == "BE10"
fusion.loc[bruxelles, "province"] = "Région de Bruxelles-Capitale"
fusion.loc[bruxelles, "code_province"] = "04000"
print(fusion["province"].isna().sum(), "province manquante")
fusion["province"].value_counts()
```

# 4 · Traiter : une ligne par commune, des variables en plus

On regroupe au niveau **commune** en gardant le nombre de lignes, puis on ajoute deux variables : la commune est-elle **complète** (ses deux sexes) ? Est-elle **urbaine** (20 000 habitants ou plus) ?

```python
par_commune = (fusion
               .groupby(["province", "code_province", "code_ins", "commune"], as_index=False)
               .agg(population=("population", "sum"),
                    lignes=("population", "size")))

par_commune["complete"] = par_commune["lignes"] == 2
par_commune["urbaine"] = par_commune["population"] >= 20000
par_commune["pop_urbaine"] = np.where(par_commune["urbaine"], par_commune["population"], 0)

print(len(par_commune), "communes ;", (~par_commune["complete"]).sum(), "incomplètes")
par_commune[~par_commune["complete"]]
```

`np.where(condition, si_vrai, si_faux)` crée la colonne `pop_urbaine` : la population si la commune est urbaine, 0 sinon. On pourra ainsi l'additionner dans le même `agg()`.

# 5 · Calculer : filtrer, puis regrouper

On **filtre** les communes complètes (une commune à qui il manque un sexe fausserait son classement), puis on **regroupe** par province.

```python
completes = par_commune[par_commune["complete"]]

indic = (completes
         .groupby(["province", "code_province"], as_index=False)
         .agg(communes=("code_ins", "size"),
              urbaines=("urbaine", "sum"),
              population=("population", "sum"),
              pop_urbaine=("pop_urbaine", "sum")))
indic["part_urbaine"] = (indic["pop_urbaine"] / indic["population"] * 100).round(1)
indic.sort_values("part_urbaine", ascending=False)
```

# 6 · Le tableau de synthèse, contrôlé

Avant de publier : la population de chaque province est-elle celle du fichier officiel de Statbel ? On joint le fichier des provinces sur leur **code**.

```python
officiel = pd.read_excel("donnees/population_provinces_2026.xlsx", header=2,
                         dtype={"code_ins": str}, dtype_backend="pyarrow")
officiel = officiel.rename(columns={"code_ins": "code_province", "total": "officiel"})

synthese = indic.merge(officiel[["code_province", "officiel"]], on="code_province",
                       how="left", validate="one_to_one")
synthese["ecart"] = synthese["population"] - synthese["officiel"]
synthese = synthese.sort_values("part_urbaine", ascending=False)
synthese[["province", "communes", "urbaines", "population", "part_urbaine", "ecart"]]
```

**À observer :** la Région de Bruxelles-Capitale est urbaine à 100 %, la Flandre orientale à 79 % ; le Luxembourg l'est le moins (18 %), avec deux communes seulement au-dessus du seuil. Un seul écart avec le fichier officiel, au Luxembourg : les deux communes incomplètes (Daverdisse et Martelange), écartées du calcul. Il s'explique : on peut publier, en le signalant.

# 6 · Le graphique

pandas dessine directement une colonne avec `.plot()`, en s'appuyant sur la bibliothèque **matplotlib**. Des barres horizontales laissent la place aux noms des provinces.

```python
import matplotlib.pyplot as plt

graphique = synthese.sort_values("part_urbaine").set_index("province")
graphique["part_urbaine"].plot.barh(color="#4c72b0")
plt.title("Part des habitants vivant dans une commune de 20 000 habitants ou plus")
plt.xlabel("% des habitants de la province")
plt.ylabel("")
plt.show()
```

::: note
Le tri **croissant** place la plus grande barre en haut : un graphique en barres se lit mieux trié.
:::

# Ce qu'il faut retenir

| Étape | Outils | Le contrôle à faire |
|---|---|---|
| Importer | boucle `for`, `read_csv`, `read_excel`, `concat` | le nombre de lignes de chaque fichier |
| Contrôler | `duplicated`, `isna`, `.str.len()`, `unique` | chaque anomalie repérée et comptée |
| Nettoyer | `drop_duplicates`, `.map(fonction)`, masque `~` | une piste d'audit |
| Fusionner | `merge(validate=, indicator=True)` | les lignes non appariées |
| Traiter | `groupby` au niveau commune, `np.where` | la complétude |
| Calculer | masque, `groupby().agg()` | les totaux, comparés à une source officielle |
| Présenter | `sort_values`, `.plot.barh()` | titre, unités, source |

::: piege
**Ce que le tableau ne dit pas.** Le seuil de 20 000 habitants est une convention : une commune rurale étendue peut le dépasser, une petite ville dense rester en dessous. Une autre définition de l'« urbain » (densité, continuité du bâti) donnerait un autre classement.
:::
