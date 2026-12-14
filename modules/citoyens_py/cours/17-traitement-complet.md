---
titre: Un traitement complet, de A à Z
resume: Toutes les étapes d'un traitement réel, dans l'ordre - importer, contrôler, coupler, ajouter des variables, filtrer et regrouper avec les poids, puis un tableau de synthèse et un graphique.
partie: Synthèse
fil_rouge: Quelle part des 18-64 ans touche une allocation de l'ONEM, et laquelle - les régions et les sexes sont-ils logés à la même enseigne ?
---

# Le besoin

On dispose de deux fichiers : l'**enquête** (une ligne par personne, avec un poids) et l'extrait de l'**ONEM** (une ligne par personne indemnisée en 2025). On doit produire un tableau : **la part des 18-64 ans indemnisés par l'ONEM, par région, par sexe et par type d'allocation**, avec un graphique.

Rien de nouveau dans cette leçon : chaque étape reprend une leçon précédente. Ce qui compte, c'est l'**enchaînement**, et les contrôles entre les étapes.

::: etape
1. **Importer** les fichiers ;
2. **Contrôler** ce qu'on a lu ;
3. **Coupler** les deux sources ;
4. **Traiter** : ajouter des variables ;
5. **Calculer** : filtrer, puis regrouper, avec les poids ;
6. **Présenter** : un tableau de synthèse et un graphique.
:::

::: piege
Rappel : ces personnes sont **fictives**. La démarche est la bonne ; les chiffres ne décrivent pas la Belgique.
:::

# 1 · Importer

Un CSV et un classeur Excel. Les identifiants et les codes sont lus en **texte**.

```python
enquete = pd.read_csv("donnees/personnes_2025.csv", sep=";",
                      dtype={"id_personne": str, "id_menage": str,
                             "id_pseudo": str, "code_ins": str})
onem = pd.read_excel("donnees/onem_allocations_2025.xlsx", header=2,
                     dtype={"id_pseudo": str})
print(enquete.shape, onem.shape)
onem.head(3)
```

::: note
Rappel de la leçon « Importer et exporter ses fichiers ». La table `personnes` de l'atelier est ce même fichier, déjà prêt : ici, on repart du fichier, comme dans un vrai traitement.
:::

# 2 · Contrôler

Avant tout calcul : les manquants, les doublons de la clé, les modalités, les valeurs impossibles.

```python
print("Manquants enquête :", enquete.isna().sum()[enquete.isna().sum() > 0].to_dict())
print("Manquants ONEM :", onem.isna().sum().sum())
print("Identifiants en double :", enquete["id_pseudo"].duplicated().sum(),
      onem["id_pseudo"].duplicated().sum())
print("Mois hors de 1 à 12 :", (~onem["mois_indemnises"].between(1, 12)).sum())
print("Montants nuls ou négatifs :", (onem["montant_annuel"] <= 0).sum())
onem["type_allocation"].value_counts()
```

**Lecture :** aucun identifiant en double, aucun mois ou montant impossible. Le diplôme manque pour 4 390 personnes : sans importance ici, on ne l'utilise pas. Le contrôle sert aussi à savoir **ce qu'on peut ignorer**.

# 3 · Coupler les deux sources

Avant de coupler : toutes les personnes de l'ONEM sont-elles dans l'enquête ? Une jointure `outer` avec `indicator=True` le dit.

```python
controle = enquete.merge(onem, on="id_pseudo", how="outer",
                         validate="one_to_one", indicator=True)
controle["_merge"].value_counts()
```

**Lecture :** aucune ligne `right_only` : chaque personne indemnisée de l'extrait est retrouvée dans l'enquête. Les `left_only` sont les répondants **sans allocation** : c'est attendu.

On peut donc enrichir l'enquête avec une jointure `left`, sans perdre ni dupliquer de répondant.

```python
couple = enquete.merge(onem, on="id_pseudo", how="left", validate="one_to_one")
print(len(enquete), "->", len(couple))
```

# 4 · Traiter : ajouter des variables

Absent du fichier de l'ONEM signifie « aucune allocation » : on le dit explicitement. Puis trois nouvelles colonnes : être indemnisé (oui / non), le montant mensuel, et le **poids des indemnisés**, pour calculer un taux pondéré.

```python
couple["type_allocation"] = couple["type_allocation"].fillna("aucune")
couple["montant_annuel"] = couple["montant_annuel"].fillna(0)

couple["indemnise"] = couple["type_allocation"] != "aucune"
couple["montant_mensuel"] = (couple["montant_annuel"] / couple["mois_indemnises"]).round(0)
couple["indemnises_pond"] = couple["indemnise"] * couple["poids"]

couple[couple["indemnise"]][["id_personne", "age", "statut", "type_allocation",
                             "mois_indemnises", "montant_mensuel", "poids"]].head(4)
```

::: note
Ici, `fillna(0)` est **légitime** : la règle dépend de ce que signifie l'absence (leçon « Empiler et fusionner des tables »). Le montant mensuel, lui, reste vide pour les non-indemnisés : diviser par un nombre de mois manquant ne donne rien, et c'est voulu.
:::

# 5 · Calculer : filtrer, puis regrouper

On **filtre** les 18-64 ans, puis on **regroupe** par région et par sexe. Un taux pondéré, c'est la somme des poids des indemnisés divisée par la somme des poids.

```python
actifs = couple[couple["age"].between(18, 64)]

stats = (actifs
         .groupby(["region", "sexe"], as_index=False)
         .agg(repondants=("id_personne", "count"),
              indemnises=("indemnise", "sum"),
              population=("poids", "sum"),
              pop_indemnisee=("indemnises_pond", "sum")))
stats["taux"] = (stats["pop_indemnisee"] / stats["population"] * 100).round(1)
stats
```

::: piege
**Échantillon ou population ?** `indemnises` compte les **répondants** ; `taux` décrit les **habitants**, grâce aux poids. Le taux sans les poids (`indemnises / repondants`) serait faussé par la surreprésentation des Bruxellois dans l'échantillon.
:::

# 6 · Le tableau de synthèse

Les régions en lignes ; en colonnes, le taux selon le **type d'allocation**, puis le taux global et le nombre de répondants indemnisés, pour juger de la solidité de chaque case.

```python
par_type = (actifs.groupby(["region", "type_allocation"])["poids"].sum()
            / actifs.groupby("region")["poids"].sum() * 100)
synthese = par_type.round(1).unstack().drop(columns="aucune")

par_region = actifs.groupby("region").agg(population=("poids", "sum"),
                                          pop_indemnisee=("indemnises_pond", "sum"),
                                          indemnises=("indemnise", "sum"))
synthese["Ensemble"] = (par_region["pop_indemnisee"] / par_region["population"] * 100).round(1)
synthese["Répondants indemnisés"] = par_region["indemnises"]
synthese
```

**Lecture :** environ une personne de 18 à 64 ans sur dix touche une allocation de l'ONEM en Wallonie et à Bruxelles, contre une sur quinze en Flandre. Le chômage complet en est la première composante à Bruxelles et en Wallonie ; en Flandre, c'est le chômage temporaire, qui concerne des personnes en emploi.

::: note
Rappel de la leçon « Calculer par groupe » : diviser deux tableaux regroupés aligne les lignes sur leurs **étiquettes** (la région), pas sur leur position.
:::

# 6 · Le graphique

Le graphique se dessine à partir de la table longue `stats`.

```python
import seaborn as sns
import matplotlib.pyplot as plt

sns.set_theme(style="whitegrid")
sns.barplot(data=stats, x="region", y="taux", hue="sexe")
plt.title("Part des 18-64 ans indemnisés par l'ONEM, 2025")
plt.xlabel("")
plt.ylabel("Indemnisés (%)")
plt.legend(title="Sexe")
plt.show()
```

**Lecture :** dans chaque région, les femmes sont un peu plus souvent indemnisées que les hommes.

# Le bilan

| Étape | Outils | Le contrôle à faire |
|---|---|---|
| Importer | `read_csv`, `read_excel`, `dtype=str` | les dimensions, les identifiants en texte |
| Contrôler | `isna`, `duplicated`, `between` | savoir ce qu'on corrige et ce qu'on ignore |
| Coupler | `merge(validate=, indicator=True)` | les personnes non retrouvées |
| Traiter | `fillna`, colonnes calculées | ce que signifie l'absence |
| Calculer | masque, `groupby().agg()` avec les poids | échantillon ou population |
| Présenter | `unstack`, `sns.barplot` | titre, unités, nombre de répondants |

::: piege
**Ce que le tableau ne dit pas.** Être indemnisé par l'ONEM n'est pas « être chômeur » : le chômage temporaire concerne des personnes en emploi, la dispense de recherche des inactifs (leçon « Empiler et fusionner des tables »). Et avec une centaine de répondants indemnisés par région, chaque taux a une **marge d'erreur** d'environ un point.
:::
