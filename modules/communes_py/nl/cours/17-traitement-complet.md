---
titre: Een volledige verwerking, van A tot Z
resume: Alle stappen van een echte verwerking, in volgorde - inlezen, controleren, koppelen, variabelen toevoegen, filteren en groeperen, en dan een overzichtstabel en een grafiek.
partie: Synthese
fil_rouge: Vanuit de ruwe gewestelijke leveringen, een tabel per gewest en per gemeentegrootte - is het aandeel vrouwen hetzelfde in kleine en grote gemeenten?
---

# De vraag

We krijgen de drie **gewestelijke leveringen** van de bevolking (één rij per gemeente en per geslacht) en moeten een tabel opleveren: **het aandeel vrouwen, per gewest en per gemeentegrootte**, met een grafiek.

Niets nieuws in deze les: elke stap herneemt een vorige les. Wat telt, is de **opeenvolging**, en de controles tussen de stappen.

::: etape
1. De bestanden **inlezen**;
2. **Controleren** wat we gelezen hebben, verbeteren of verwijderen;
3. **Koppelen** met de referentietabel `gemeenten`;
4. **Verwerken**: variabelen toevoegen;
5. **Berekenen**: filteren, dan groeperen;
6. **Voorstellen**: een overzichtstabel en een grafiek.
:::

# 1 · Inlezen

Drie bestanden, drie formaten. De NIS-code wordt altijd als **tekst** gelezen.

```python
bxl = pd.read_csv("gegevens/bevolking_brussel_2026.csv", sep=";", dtype={"nis_code": str})
vla = pd.read_excel("gegevens/bevolking_vlaanderen_2026.xlsx", header=2, dtype={"nis_code": str})
wal = pd.read_csv("gegevens/bevolking_wallonie_2026.txt", sep="\t", dtype={"nis_code": str})

bxl["gewest"], vla["gewest"], wal["gewest"] = "Brussel", "Vlaanderen", "Wallonië"
leveringen = pd.concat([bxl, vla, wal], ignore_index=True)
print(len(bxl) + len(vla) + len(wal), "->", len(leveringen))
leveringen.head(3)
```

::: note
Herhaling van de lessen « Je bestanden inlezen en wegschrijven » en « Tabellen stapelen en koppelen ». Onmiddellijke controle: het aantal gestapelde rijen is de som van de drie bestanden.
:::

# 2 · Controleren

Vóór elke berekening bekijken we wat we gelezen hebben: de types, de ontbrekende waarden, de dubbels, de categorieën, de onmogelijke waarden.

```python
print(leveringen.dtypes, "\n")
print("Ontbrekend:", leveringen.isna().sum().to_dict())
print("Dubbels:", leveringen.duplicated().sum())
print("Slecht gevormde codes:", (leveringen["nis_code"].str.len() != 5).sum())
print("Negatieve bevolking:", (leveringen["bevolking"] < 0).sum())
leveringen["geslacht"].value_counts()
```

**Interpretatie:** één ontbrekende bevolking, één dubbel, één slecht gevormde code, één negatieve bevolking en een kleine `v`. Het zijn de afwijkingen uit de les « Een tabel opschonen ».

# 2 · Verbeteren, verwijderen

Wat slecht geschreven is, verbeteren we; wat ontbreekt of onmogelijk is, verwijderen we, en we houden het bij.

```python
schoon = leveringen.drop_duplicates().copy()
schoon["nis_code"] = schoon["nis_code"].str.strip()
schoon["geslacht"] = schoon["geslacht"].str.strip().str.upper()

af_te_wijzen = schoon["bevolking"].isna() | (schoon["bevolking"] < 0)
afgewezen = schoon[af_te_wijzen]
schoon = schoon[~af_te_wijzen].copy()
schoon["bevolking"] = schoon["bevolking"].astype(int)

print(len(leveringen), "gelezen;", len(schoon), "behouden;", len(afgewezen), "afgewezen")
afgewezen[["nis_code", "gemeente", "geslacht", "bevolking"]]
```

# 3 · Koppelen met de referentietabel

De tabel `gemeenten` (de officiële bevolking) brengt de **provincie** en het **officiële totaal** van elke gemeente aan. Vóór het koppelen: is de sleutel uniek aan de rechterkant?

```python
referentie = gemeenten[["nis_code", "provincie", "totaal"]]
print("Dubbele codes in de referentie:", referentie["nis_code"].duplicated().sum())

koppeling = schoon.merge(referentie, on="nis_code", how="left",
                         validate="many_to_one", indicator=True)
print(len(schoon), "->", len(koppeling))
koppeling["_merge"].value_counts()
```

**Interpretatie:** slechts één rij wordt niet teruggevonden in de referentie. Welke?

```python
koppeling[koppeling["_merge"] == "left_only"][["nis_code", "gemeente", "geslacht", "bevolking"]]
```

::: piege
De code « 99999 » bestaat niet: we verwijderen ze, en noteren het. Een niet-gekoppelde rij mag nooit zonder verklaring verdwijnen. Ze liet ook een ontbrekend `totaal` achter, waardoor de kolom decimaal werd: `.astype(int)` zet ze terug als gehele getallen.
:::

```python
koppeling = koppeling[koppeling["_merge"] == "both"].drop(columns="_merge")
koppeling["totaal"] = koppeling["totaal"].astype(int)
len(koppeling)
```

# 4 · Verwerken: één rij per gemeente

Om een aandeel vrouwen te berekenen, moeten mannen en vrouwen **op dezelfde rij** staan: we zetten de geslachten in kolommen.

```python
per_gemeente = koppeling.pivot_table(index=["nis_code", "gemeente", "gewest", "provincie", "totaal"],
                                     columns="geslacht", values="bevolking", aggfunc="sum")
per_gemeente = per_gemeente.reset_index()
per_gemeente.columns.name = None
per_gemeente[["M", "V"]] = per_gemeente[["M", "V"]].fillna(0).astype(int)
print(len(per_gemeente), "gemeenten")
per_gemeente.head(3)
```

::: note
`totaal` (het officiële cijfer) staat in de index: het volgt elke gemeente zonder herberekend te worden. Een gemeente zonder een van beide geslachten zou een leeg vak hebben: `fillna(0)` vervangt het door 0, wat hier klopt (geen enkele rij geleverd). Herhaling van de les « Een tabel vormgeven ».
:::

# 4 · Verwerken: variabelen toevoegen

Drie nieuwe kolommen: de geleverde bevolking, het aandeel vrouwen, een grootteklasse. En een indicator van **volledigheid**: heeft de gemeente beide geslachten, en komt haar totaal overeen met het officiële cijfer?

```python
per_gemeente["geleverd"] = per_gemeente["M"] + per_gemeente["V"]
per_gemeente["aandeel_vrouwen"] = (per_gemeente["V"] / per_gemeente["geleverd"] * 100).round(1)
per_gemeente["grootte"] = pd.cut(per_gemeente["geleverd"],
                                 bins=[0, 10000, 20000, 50000, 600000],
                                 labels=["< 10 000", "10-20 000", "20-50 000", "50 000 en +"])
per_gemeente["volledig"] = per_gemeente["geleverd"] == per_gemeente["totaal"]

print(per_gemeente["volledig"].value_counts())
per_gemeente[~per_gemeente["volledig"]][["gemeente", "M", "V", "geleverd", "totaal"]]
```

**Interpretatie:** twee gemeenten, Daverdisse en Martelange, verloren een rij bij het opschonen: hun aandeel vrouwen heeft geen betekenis.

# 5 · Berekenen: filteren, dan groeperen

We **filteren** de volledige gemeenten, en **groeperen** dan per gewest en per grootte. Het aandeel vrouwen berekenen we op de **sommen** (en niet door het gemiddelde te nemen van de aandelen van elke gemeente).

```python
volledige = per_gemeente[per_gemeente["volledig"]]

stats = (volledige
         .groupby(["gewest", "grootte"], as_index=False, observed=True)
         .agg(gemeenten=("gemeente", "count"),
              inwoners=("geleverd", "sum"),
              vrouwen=("V", "sum")))
stats["aandeel_vrouwen"] = (stats["vrouwen"] / stats["inwoners"] * 100).round(2)
stats
```

::: usage
`observed=True` houdt alleen de combinaties die bestaan: in Brussel is er geen enkele gemeente met minder dan 10 000 inwoners.
:::

::: piege
**Gemiddelde van de aandelen of aandeel van de sommen?** `volledige["aandeel_vrouwen"].mean()` geeft Herstappe (78 inwoners) hetzelfde gewicht als Antwerpen (565 615). Om de **inwoners** te beschrijven, delen we de som van de vrouwen door de som van de inwoners.
:::

# 6 · De overzichtstabel

De gewesten in rijen, de groottes in kolommen: dat is de gevraagde tabel.

```python
overzicht = stats.pivot_table(index="gewest", columns="grootte", values="aandeel_vrouwen",
                              observed=True)
overzicht
```

We voegen voor elk gewest het aandeel vrouwen **alle groottes samen** toe, en een controle: de inwoners van de tabel, vergeleken met het officiële totaal.

```python
geheel = volledige.groupby("gewest").agg(inwoners=("geleverd", "sum"), vrouwen=("V", "sum"))
overzicht["Geheel"] = (geheel["vrouwen"] / geheel["inwoners"] * 100).round(2)

print("Gedekte inwoners:", stats["inwoners"].sum(), "op", gemeenten["totaal"].sum())
overzicht
```

**Interpretatie:** in de drie gewesten zijn er iets meer vrouwen dan mannen (51,0 % in Brussel en Wallonië, 50,5 % in Vlaanderen). De grootte van de gemeente speelt niet overal op dezelfde manier: het aandeel is bijna constant in Vlaanderen, hoger in de middelgrote gemeenten (10 000 tot 50 000 inwoners) in Wallonië. De tabel dekt alle inwoners, behalve de 3 539 van de twee onvolledige gemeenten.

# 6 · De grafiek

Een grafiek tekenen we vanuit een **lange** tabel: `stats` is geschikt zoals ze is.

```python
import seaborn as sns
import matplotlib.pyplot as plt

sns.set_theme(style="whitegrid")
sns.pointplot(data=stats, x="grootte", y="aandeel_vrouwen", hue="gewest")
plt.axhline(50, color="grey", linestyle="--")
plt.title("Aandeel vrouwen volgens de grootte van de gemeente, 1 januari 2026")
plt.xlabel("Inwoners van de gemeente")
plt.ylabel("Vrouwen (%)")
plt.show()
```

::: note
De stippellijn duidt de gelijkheid aan (50 %). Punten verbonden door lijnen passen hier, want de groottes zijn **geordend**: je leest het profiel van elk gewest. Let op de schaal: de verticale as beslaat amper anderhalf procentpunt, wat de verschillen uitvergroot.
:::

# De balans

| Stap | Hulpmiddelen | De controle |
|---|---|---|
| Inlezen | `read_csv`, `read_excel`, `concat` | het aantal rijen |
| Controleren | `dtypes`, `isna`, `duplicated`, `value_counts` | elke afwijking opgespoord en geteld |
| Verbeteren, verwijderen | `str.strip`, `str.upper`, masker `~` | een tabel met afgewezen rijen |
| Koppelen | `merge(validate=, indicator=True)` | de niet-gekoppelde rijen |
| Verwerken | `pivot_table`, `pd.cut`, berekende kolommen | de volledigheid |
| Berekenen | masker, `groupby().agg()` | de gedekte totalen |
| Voorstellen | `pivot_table`, `sns.pointplot` | titel, eenheden, bron |

::: piege
**Wat de tabel niet zegt.** Een hoger aandeel vrouwen in sommige gemeenten kan te maken hebben met de **leeftijd** (vrouwen leven langer, en ouderen zijn talrijk in de stad), met de aantrekkingskracht van steden voor studies of werk… Deze tabel beschrijft; ze verklaart niet.
:::
