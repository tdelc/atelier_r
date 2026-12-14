---
titre: Een volledige verwerking, van A tot Z
resume: Alle stappen van de vijf halve dagen, in volgorde - inlezen, controleren, opschonen, koppelen, variabelen toevoegen, filteren en groeperen, en dan een overzichtstabel en een grafiek.
partie: Synthese · Een verwerking van A tot Z
fil_rouge: Welke provincies zijn het meest « stedelijk » - welk aandeel van hun inwoners woont in een gemeente met meer dan 20 000 inwoners?
---

# De vraag

We krijgen de drie **gewestelijke bestanden** van de bevolking (één rij per gemeente en per geslacht) en moeten **per provincie** opleveren: het aantal gemeenten, de bevolking, en het aandeel inwoners dat in een gemeente met **20 000 inwoners of meer** woont. Met een grafiek.

Niets nieuws in deze les: elke stap herneemt een halve dag. Wat telt, is de **opeenvolging**, en de controles tussen de stappen.

1. De bestanden **inlezen** (halve dagen 1 en 2);
2. **Controleren**, dan **opschonen** (halve dagen 2 tot 4);
3. **Koppelen** met de NUTS-nomenclatuur (halve dag 5);
4. **Verwerken**: variabelen toevoegen (halve dag 4);
5. **Berekenen**: filteren, dan groeperen (halve dagen 4 en 5);
6. **Voorstellen**: een overzichtstabel en een grafiek.

# 1 · Inlezen: een lus over de bestanden

Drie bestanden, drie formaten: een lus kiest de juiste leesfunctie volgens de extensie, en voegt het gewest toe.

```python
import pandas as pd
import numpy as np

bestanden = {"Brussel": "gegevens/bevolking_brussel_2026.csv",
             "Vlaanderen": "gegevens/bevolking_vlaanderen_2026.xlsx",
             "Wallonië": "gegevens/bevolking_wallonie_2026.txt"}

tabellen = []
for gewest, pad in bestanden.items():
    if pad.endswith(".xlsx"):
        t = pd.read_excel(pad, header=2, dtype={"nis_code": str},
                          dtype_backend="pyarrow")
    elif pad.endswith(".txt"):
        t = pd.read_csv(pad, sep="\t", dtype={"nis_code": str},
                        dtype_backend="pyarrow")
    else:
        t = pd.read_csv(pad, sep=";", dtype={"nis_code": str},
                        dtype_backend="pyarrow")
    t["gewest"] = gewest
    tabellen.append(t)
    print(gewest, ":", len(t), "rijen")

ruw = pd.concat(tabellen, ignore_index=True)
print("Totaal:", len(ruw), "rijen")
```

# 2 · Controleren

We **sporen op** zonder iets te wijzigen: dubbels, ontbrekende waarden, categorieën, slecht gevormde codes, onmogelijke waarden.

```python
print("Dubbels:", ruw.duplicated().sum())
print("Ontbrekende bevolking:", ruw["bevolking"].isna().sum())
print("Negatieve bevolking:", (ruw["bevolking"] < 0).sum())
print("Slecht gevormde codes:", (ruw["nis_code"].str.len() != 5).sum())
print("Geslachten:", ruw["geslacht"].unique().tolist())
```

**Om te observeren:** vijf afwijkingen, die we al tegenkwamen: een dubbel, een ontbrekende bevolking, een negatieve bevolking, een code met een spatie ervoor, een kleine `v`.

# 2 · Opschonen, en bijhouden wat je doet

De functies van `outils_cursus` (halve dag 3) harmoniseren de code en het geslacht. Wat niet verbeterd kan worden, wordt verwijderd en geteld.

```python
from outils_cursus import harmoniseer_code, harmoniseer_geslacht

stappen = [("inlezen", len(ruw))]
schoon = ruw.drop_duplicates().copy()
stappen.append(("zonder dubbels", len(schoon)))

schoon["nis_code"] = schoon["nis_code"].map(harmoniseer_code)
schoon["geslacht"] = schoon["geslacht"].map(harmoniseer_geslacht)

te_verwijderen = (schoon["bevolking"].isna() | (schoon["bevolking"] < 0)
                  | schoon["geslacht"].isna())
verwijderd = schoon[te_verwijderen]
schoon = schoon[~te_verwijderen]
stappen.append(("geldige bevolking", len(schoon)))

print(verwijderd[["nis_code", "gemeente", "geslacht", "bevolking"]])
pd.DataFrame(stappen, columns=["stap", "rijen"])
```

# 3 · Koppelen: van gemeente naar provincie

Zoals in « Consolideren en herlezen met DuckDB »: de **geldige** gemeenten geven het arrondissement (`nuts3`), waarvan de eerste vier tekens de provincie geven (`nuts2`).

```python
ref = pd.read_csv("referenties/nuts_lau_2027.txt", sep="|",
                  encoding="cp1252", dtype_backend="pyarrow")
geldig = ref["DT_VLDT_STOP"] == "31/12/9999"

gemeenten_ref = (ref[(ref["CD_LVL"] == 4) & geldig]
                 .rename(columns={"CD_MUNTY_REFNIS": "nis_code", "CD_LVL_SUP": "nuts3"})
                 [["nis_code", "nuts3"]])
provincies = (ref[(ref["CD_LVL"] == 2) & geldig]
              .rename(columns={"CD_LAU": "nuts2", "TX_DESCR_NL": "provincie",
                               "CD_MUNTY_REFNIS": "code_provincie"})
              [["nuts2", "provincie", "code_provincie"]])

koppeling = schoon.merge(gemeenten_ref, on="nis_code", how="left",
                         validate="many_to_one", indicator=True)
print(len(schoon), "->", len(koppeling))
print(koppeling["_merge"].value_counts().to_dict())
koppeling[koppeling["_merge"] == "left_only"][["nis_code", "gemeente", "bevolking"]]
```

**Om te observeren:** hetzelfde aantal rijen vóór en na: de sleutel is uniek in de referentie. Eén rij wordt niet gekoppeld: de gemeente « 99999 », die niet bestaat. We verwijderen ze, en noteren het.

```python
koppeling = koppeling[koppeling["_merge"] == "both"].drop(columns="_merge")
koppeling["nuts2"] = koppeling["nuts3"].str.slice(0, 4)
koppeling = koppeling.merge(provincies, on="nuts2", how="left", validate="many_to_one")

# Brussel: geen provincie, een ontbrekende naam in de nomenclatuur (zie « Koppeling »)
brussel = koppeling["nuts2"] == "BE10"
koppeling.loc[brussel, "provincie"] = "Brussels Hoofdstedelijk Gewest"
koppeling.loc[brussel, "code_provincie"] = "04000"
print(koppeling["provincie"].isna().sum(), "ontbrekende provincie")
koppeling["provincie"].value_counts()
```

# 4 · Verwerken: één rij per gemeente, extra variabelen

We groeperen op **gemeenteniveau** en houden het aantal rijen bij, daarna voegen we twee variabelen toe: is de gemeente **volledig** (beide geslachten)? Is ze **stedelijk** (20 000 inwoners of meer)?

```python
per_gemeente = (koppeling
                .groupby(["provincie", "code_provincie", "nis_code", "gemeente"], as_index=False)
                .agg(bevolking=("bevolking", "sum"),
                     rijen=("bevolking", "size")))

per_gemeente["volledig"] = per_gemeente["rijen"] == 2
per_gemeente["stedelijk"] = per_gemeente["bevolking"] >= 20000
per_gemeente["bev_stedelijk"] = np.where(per_gemeente["stedelijk"], per_gemeente["bevolking"], 0)

print(len(per_gemeente), "gemeenten;", (~per_gemeente["volledig"]).sum(), "onvolledig")
per_gemeente[~per_gemeente["volledig"]]
```

`np.where(voorwaarde, indien_waar, indien_onwaar)` maakt de kolom `bev_stedelijk`: de bevolking als de gemeente stedelijk is, anders 0. Zo kunnen we ze in dezelfde `agg()` optellen.

# 5 · Berekenen: filteren, dan groeperen

We **filteren** de volledige gemeenten (een gemeente zonder een van beide geslachten zou haar klassering vertekenen), en **groeperen** dan per provincie.

```python
volledige = per_gemeente[per_gemeente["volledig"]]

indic = (volledige
         .groupby(["provincie", "code_provincie"], as_index=False)
         .agg(gemeenten=("nis_code", "size"),
              stedelijke=("stedelijk", "sum"),
              bevolking=("bevolking", "sum"),
              bev_stedelijk=("bev_stedelijk", "sum")))
indic["aandeel_stedelijk"] = (indic["bev_stedelijk"] / indic["bevolking"] * 100).round(1)
indic.sort_values("aandeel_stedelijk", ascending=False)
```

# 6 · De overzichtstabel, gecontroleerd

Vóór het publiceren: is de bevolking van elke provincie die van het officiële bestand van Statbel? We koppelen het bestand van de provincies op hun **code**.

```python
officieel = pd.read_excel("gegevens/bevolking_provincies_2026.xlsx", header=2,
                          dtype={"nis_code": str}, dtype_backend="pyarrow")
officieel = officieel.rename(columns={"nis_code": "code_provincie", "totaal": "officieel"})

overzicht = indic.merge(officieel[["code_provincie", "officieel"]], on="code_provincie",
                        how="left", validate="one_to_one")
overzicht["verschil"] = overzicht["bevolking"] - overzicht["officieel"]
overzicht = overzicht.sort_values("aandeel_stedelijk", ascending=False)
overzicht[["provincie", "gemeenten", "stedelijke", "bevolking", "aandeel_stedelijk", "verschil"]]
```

**Om te observeren:** het Brussels Hoofdstedelijk Gewest is voor 100 % stedelijk, Oost-Vlaanderen voor 79 %; Luxemburg het minst (18 %), met slechts twee gemeenten boven de drempel. Eén enkel verschil met het officiële bestand, in Luxemburg: de twee onvolledige gemeenten (Daverdisse en Martelange), die uit de berekening zijn verwijderd. Het is verklaard: we kunnen publiceren, met een vermelding.

# 6 · De grafiek

pandas tekent een kolom rechtstreeks met `.plot()`, op basis van de bibliotheek **matplotlib**. Horizontale staven laten ruimte voor de namen van de provincies.

```python
import matplotlib.pyplot as plt

grafiek = overzicht.sort_values("aandeel_stedelijk").set_index("provincie")
grafiek["aandeel_stedelijk"].plot.barh(color="#4c72b0")
plt.title("Aandeel inwoners in een gemeente met 20 000 inwoners of meer")
plt.xlabel("% van de inwoners van de provincie")
plt.ylabel("")
plt.show()
```

::: note
Door **oplopend** te sorteren staat de langste staaf bovenaan: een staafdiagram leest beter als het gesorteerd is.
:::

# Wat je moet onthouden

| Stap | Hulpmiddelen | De controle |
|---|---|---|
| Inlezen | lus `for`, `read_csv`, `read_excel`, `concat` | het aantal rijen van elk bestand |
| Controleren | `duplicated`, `isna`, `.str.len()`, `unique` | elke afwijking opgespoord en geteld |
| Opschonen | `drop_duplicates`, `.map(functie)`, masker `~` | een auditspoor |
| Koppelen | `merge(validate=, indicator=True)` | de niet-gekoppelde rijen |
| Verwerken | `groupby` op gemeenteniveau, `np.where` | de volledigheid |
| Berekenen | masker, `groupby().agg()` | de totalen, vergeleken met een officiële bron |
| Voorstellen | `sort_values`, `.plot.barh()` | titel, eenheden, bron |

::: piege
**Wat de tabel niet zegt.** De drempel van 20 000 inwoners is een conventie: een uitgestrekte landelijke gemeente kan hem overschrijden, een dichtbebouwd stadje eronder blijven. Een andere definitie van « stedelijk » (dichtheid, aaneengesloten bebouwing) zou een andere rangschikking geven.
:::
