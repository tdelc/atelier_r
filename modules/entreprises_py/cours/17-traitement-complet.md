---
titre: Un traitement complet, de A à Z
resume: Toutes les étapes d'un traitement réel, dans l'ordre - importer, contrôler, fusionner, ajouter des variables, filtrer et regrouper, puis un tableau de synthèse et un graphique.
partie: Synthèse
fil_rouge: Un poste n'est pas un temps plein - dans quels secteurs l'emploi salarié est-il le plus « à temps partiel », et la taille de l'employeur y change-t-elle quelque chose ?
---

# Le besoin

On dispose de deux fichiers : l'extrait de la **BCE** (une ligne par entreprise) et l'emploi déclaré à l'**ONSS** (postes et équivalents temps plein, ETP). On doit produire un tableau : **combien d'ETP représente un poste, selon le secteur et la taille de l'employeur**, avec un graphique.

Rien de nouveau dans cette leçon : chaque étape reprend une leçon précédente. Ce qui compte, c'est l'**enchaînement**, et les contrôles entre les étapes.

::: etape
1. **Importer** les fichiers ;
2. **Contrôler** ce qu'on a lu ;
3. **Fusionner** les deux sources ;
4. **Traiter** : ajouter des variables ;
5. **Calculer** : filtrer, puis regrouper ;
6. **Présenter** : un tableau de synthèse et un graphique.
:::

# 1 · Importer

Deux CSV « à la belge » : point-virgule et virgule décimale. Les numéros et les codes sont lus en **texte**.

```python
bce = pd.read_csv("donnees/entreprises_2025.csv", sep=";", decimal=",",
                  dtype={"num_entreprise": str, "nace": str, "code_ins": str})
onss = pd.read_csv("donnees/onss_emploi_2025.csv", sep=";", decimal=",",
                   dtype={"num_entreprise": str, "nace_onss": str})
print(bce.shape, onss.shape)
onss.head(3)
```

::: note
Rappel de la leçon « Importer et exporter ses fichiers ». La table `entreprises` de l'atelier est ce même fichier, déjà prêt : ici, on repart du fichier, comme dans un vrai traitement.
:::

# 2 · Contrôler

Avant tout calcul : les types, les manquants, les doublons de la clé, les valeurs impossibles.

```python
print(bce.dtypes, "\n")
print("Manquants BCE :", bce.isna().sum()[bce.isna().sum() > 0].to_dict())
print("Manquants ONSS :", onss.isna().sum().sum())
print("Numéros en double :", bce["num_entreprise"].duplicated().sum(),
      onss["num_entreprise"].duplicated().sum())
print("ETP supérieurs aux postes :", (onss["etp"] > onss["postes"]).sum())
onss[["postes", "etp"]].describe().round(1)
```

**Lecture :** aucun numéro en double, aucun ETP supérieur au nombre de postes. Le chiffre d'affaires manque pour 1 373 entreprises : sans importance ici, on ne l'utilise pas. Le contrôle sert aussi à savoir **ce qu'on peut ignorer**.

```python
bce["emploi"].eq(0).sum()
```

**Lecture :** plus de la moitié des entreprises n'ont aucun salarié (indépendants, sociétés sans personnel). Elles n'ont pas de déclaration ONSS : on ne garde que les **employeurs** avant de fusionner.

# 3 · Fusionner les deux sources

```python
employeurs = bce[bce["emploi"] > 0]

fusion = employeurs.merge(onss, on="num_entreprise", how="outer",
                          validate="one_to_one", indicator=True)
print(len(employeurs), "employeurs ;", len(onss), "déclarations ;", len(fusion), "lignes")
fusion["_merge"].value_counts()
```

**Lecture :** 4 960 employeurs se retrouvent des deux côtés. Les 10 autres lignes ne seront pas dans le tableau : on les regarde avant de les écarter.

```python
fusion[fusion["_merge"] != "both"][["num_entreprise", "secteur", "emploi", "postes", "_merge"]]
```

::: piege
Un employeur sans déclaration ONSS (`left_only`) ou une déclaration sans entreprise (`right_only`) n'est pas une erreur à corriger en silence : c'est une ligne à **signaler**. Ici, 10 lignes sur près de 5 000 : on les écarte, en le disant.
:::

```python
apparies = fusion[fusion["_merge"] == "both"].drop(columns="_merge").copy()
apparies["postes"] = apparies["postes"].astype(int)    # décimal à cause des lignes non appariées
print(len(apparies), "employeurs ;", apparies["postes"].sum(), "postes")
```

# 4 · Traiter : ajouter des variables

Deux nouvelles colonnes : les **ETP par poste** (1 = tout le monde à temps plein) et une **classe de taille** selon le nombre de postes.

```python
apparies["etp_par_poste"] = (apparies["etp"] / apparies["postes"]).round(2)
apparies["taille"] = pd.cut(apparies["postes"],
                            bins=[0, 9, 49, 249, 100000],
                            labels=["1-9", "10-49", "50-249", "250 et +"])

print(apparies["taille"].value_counts().sort_index())
apparies[["num_entreprise", "secteur", "postes", "etp", "etp_par_poste", "taille"]].head(4)
```

::: note
Rappel de la leçon « Créer des variables » : `pd.cut()` range une valeur dans un intervalle. `bins=[0, 9, …]` signifie « de 1 à 9 », « de 10 à 49 »… (la borne de gauche est exclue).
:::

# 5 · Calculer : par secteur

Un premier regroupement, sur tous les employeurs : les postes, les ETP et leur rapport, par secteur. Le rapport se calcule sur les **sommes**.

```python
par_secteur = (apparies
               .groupby("secteur", as_index=False)
               .agg(employeurs=("num_entreprise", "count"),
                    postes=("postes", "sum"),
                    etp=("etp", "sum")))
par_secteur["etp_par_poste"] = (par_secteur["etp"] / par_secteur["postes"]).round(2)
par_secteur.sort_values("postes", ascending=False).head(6)
```

::: piege
**Moyenne des rapports ou rapport des sommes ?** `apparies["etp_par_poste"].mean()` donne le même poids à un indépendant avec un salarié qu'à un hôpital de 3 000 postes. Pour décrire les **postes**, on divise la somme des ETP par la somme des postes.
:::

# 5 · Calculer : filtrer, puis regrouper

On garde les **six secteurs** qui comptent le plus de postes (un filtre avec `isin()`), puis on regroupe par secteur **et** par taille.

```python
grands = par_secteur.nlargest(6, "postes")["secteur"]
selection = apparies[apparies["secteur"].isin(grands)]

stats = (selection
         .groupby(["secteur", "taille"], as_index=False, observed=True)
         .agg(employeurs=("num_entreprise", "count"),
              postes=("postes", "sum"),
              etp=("etp", "sum")))
stats["etp_par_poste"] = (stats["etp"] / stats["postes"]).round(2)
print(len(selection), "employeurs sur", len(apparies), ";",
      round(selection["postes"].sum() / apparies["postes"].sum() * 100), "% des postes")
stats.head(8)
```

# 6 · Le tableau de synthèse

Les secteurs en lignes, les tailles en colonnes, les ETP par poste dans les cases. Une colonne « Ensemble » et le nombre de postes complètent le tableau.

```python
synthese = stats.pivot_table(index="secteur", columns="taille", values="etp_par_poste",
                             observed=True)
ensemble = par_secteur.set_index("secteur")
synthese["Ensemble"] = ensemble["etp_par_poste"]
synthese["Postes"] = ensemble["postes"]
synthese.sort_values("Ensemble")
```

**Lecture :** dans les services administratifs et l'horeca, un poste vaut à peine plus d'un demi-temps plein (0,62 et 0,64 ETP) ; dans l'industrie, presque un temps plein (0,95). L'écart entre secteurs est plus grand que l'écart entre tailles, mais la taille compte aussi : dans l'industrie comme dans les services administratifs, les grands employeurs offrent davantage de temps plein. Les cases vides sont des combinaisons sans aucun employeur.

::: piege
**Une case vide ou fondée sur trop peu d'employeurs** ne se publie pas telle quelle : vérifiez la colonne `employeurs` de `stats` (le secret statistique interdit souvent de publier une case de moins de trois entreprises).
:::

# 6 · Le graphique

Le graphique se dessine à partir de la table longue `stats`.

```python
import seaborn as sns
import matplotlib.pyplot as plt

sns.set_theme(style="whitegrid")
sns.barplot(data=stats, x="etp_par_poste", y="secteur", hue="taille")
plt.axvline(1, color="grey", linestyle="--")
plt.title("ETP par poste selon le secteur et la taille de l'employeur, 2025")
plt.xlabel("ETP par poste (1 = temps plein)")
plt.ylabel("")
plt.legend(title="Postes")
plt.show()
```

::: note
La ligne pointillée marque le temps plein. Des barres **horizontales** laissent la place aux libellés longs des secteurs.
:::

# Le bilan

| Étape | Outils | Le contrôle à faire |
|---|---|---|
| Importer | `read_csv(sep=, decimal=, dtype=)` | les dimensions, les types |
| Contrôler | `isna`, `duplicated`, `describe` | savoir ce qu'on corrige et ce qu'on ignore |
| Fusionner | `merge(validate=, indicator=True)` | les lignes non appariées |
| Traiter | colonnes calculées, `pd.cut` | la répartition des classes |
| Calculer | masque `isin`, `groupby().agg()` | la part des postes couverte |
| Présenter | `pivot_table`, `sns.barplot` | titre, unités, secret statistique |

::: piege
**Ce que le tableau ne dit pas.** Un faible nombre d'ETP par poste peut venir du temps partiel choisi ou subi, des contrats courts (un poste occupé une partie de l'année), des étudiants… Les données de l'ONSS mesurent le volume de travail, pas ses raisons.
:::
