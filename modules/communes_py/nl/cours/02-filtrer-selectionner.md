---
titre: Filteren en selecteren
resume: Bepaalde rijen behouden met een voorwaarde tussen vierkante haken of met query(), bepaalde kolommen met [[...]]; voorwaarden combineren.
partie: De basis
fil_rouge: We zijn maar in een deel van de gemeenten geïnteresseerd: bijvoorbeeld de Waalse gemeenten met meer dan 20 000 inwoners, met alleen hun naam en bevolking.
---

# Rijen filteren op voorwaarden

Een voorwaarde op een kolom geeft een *Series* van booleans (`True` of `False`, één per rij). Tussen vierkante haken na de tabel behoudt ze de rijen die **waar** zijn.

Welke gemeenten tellen meer dan 100 000 inwoners?

```python
gemeenten[gemeenten["totaal"] > 100000]
```

Om te combineren: `&` (en), `|` (of), `~` (niet), met **haakjes rond elke voorwaarde**. `.isin([...])` test of een waarde in een lijst staat.

```python
wallonie = gemeenten[(gemeenten["gewest"] == "Wallonië") & (gemeenten["totaal"] > 50000)]
print(wallonie.shape)
steden = gemeenten[gemeenten["gemeente"].isin(["Luik", "Namen", "Charleroi", "Bergen"])]
print(steden.shape)
buiten_vlaanderen = gemeenten[~(gemeenten["gewest"] == "Vlaanderen")]
print(buiten_vlaanderen.shape)
```

Om in één keer te filteren **en** bepaalde kolommen te behouden: `.loc[rijen, kolommen]`.

```python
gemeenten.loc[(gemeenten["provincie"] == "Luik") & (gemeenten["totaal"] > 30000),
              ["gemeente", "totaal"]]
```

::: piege
Tussen twee voorwaarden werken `and` en `or` hier niet: je hebt `&` en `|` nodig. En zonder haakjes geeft `gemeenten["gewest"] == "Wallonië" & gemeenten["totaal"] > 50000` een fout, omdat `&` vóór `==` komt.
:::

::: sas
`WHERE gewest = 'Wallonië' and totaal > 50000;`
:::

# Een alternatief: query()

Hetzelfde kan ook met `.query()`: de voorwaarde is een zin tussen aanhalingstekens, zonder de naam van de tabel te herhalen.

Welke gemeenten tellen meer dan 100 000 inwoners?

```python
gemeenten.query("totaal > 100000")
```

::: usage
`.query("voorwaarde")` behoudt de rijen waarvoor de voorwaarde **waar** is. De voorwaarde staat tussen aanhalingstekens, met de namen van de kolommen.
:::

::: note
Beide schrijfwijzen geven hetzelfde resultaat. `query()` is korter en staat dichter bij de `WHERE` van SAS: de rest van de cursus gebruikt het vaak. De vierkante haken werken overal en zijn heel gangbaar in code die je online vindt: je moet ze allebei kunnen lezen.
:::

::: sas
`WHERE totaal > 100000;`
:::

# De vergelijkingsoperatoren

| Operator | Betekenis | Voorbeeld |
|---|---|---|
| `==` | gelijk aan | `provincie == 'Namen'` |
| `!=` | verschillend van | `gewest != 'Vlaanderen'` |
| `>`, `>=` | groter dan (of gelijk) | `totaal >= 50000` |
| `<`, `<=` | kleiner dan (of gelijk) | `totaal < 1000` |

```python
gemeenten.query("totaal < 2000")
```

**Interpretatie:** 4 gemeenten tellen minder dan 2 000 inwoners. De kleinste van België, Herstappe (Limburg), telt er 78.

::: piege
**Gelijk aan schrijf je `==`** (twee tekens). Eén `=` dient om een resultaat onder een naam te bewaren. In SAS dient `=` voor allebei: dat is in het begin de meest gemaakte fout.
:::

# Tekst staat tussen aanhalingstekens

In een voorwaarde op een tekstkolom staat de waarde tussen **enkele** aanhalingstekens, omdat de hele voorwaarde al tussen dubbele aanhalingstekens staat.

```python
gemeenten.query("provincie == 'Luxemburg'")
```

::: piege
Hoofdletters en accenten tellen: `'luik'` of `'Luxembourg'` vinden niets. Bekijk bij twijfel de exacte waarden met `gemeenten["provincie"].unique()`.
:::

```python
gemeenten["provincie"].unique()
```

# Meerdere voorwaarden: and, or

- `and`: **beide** voorwaarden zijn waar;
- `or`: **minstens één** van de voorwaarden is waar.

De Waalse gemeenten met meer dan 50 000 inwoners:

```python
gemeenten.query("gewest == 'Wallonië' and totaal > 50000")
```

De gemeenten van Namen **of** Luxemburg met minder dan 3 000 inwoners: de haakjes bepalen de volgorde.

```python
gemeenten.query("(provincie == 'Namen' or provincie == 'Luxemburg') and totaal < 3000")
```

::: sas
`WHERE (provincie = 'Namen' or provincie = 'Luxemburg') and totaal < 3000;`
:::

# in: een lijst van waarden

Voor meerdere waarden van eenzelfde kolom zijn `in` en een lijst tussen vierkante haken korter dan een reeks `or`.

```python
gemeenten.query("gemeente in ['Luik', 'Namen', 'Charleroi', 'Bergen']")
```

::: sas
`WHERE gemeente in ('Luik', 'Namen', 'Charleroi', 'Bergen');`
:::

# [[...]]: bepaalde kolommen behouden

Een **lijst** van kolomnamen, tussen dubbele vierkante haken, behoudt die kolommen, in die volgorde.

```python
gemeenten[["gemeente", "provincie", "totaal"]]
```

::: usage
- De buitenste haken betekenen « neem in de tabel… »; de binnenste vormen de **lijst** van kolommen.
- Met enkele haken, `gemeenten["totaal"]`, krijg je één kolom (zie « Aan de slag »).
:::

::: sas
`KEEP gemeente provincie totaal;`
:::

# drop(): kolommen weglaten

```python
gemeenten.drop(columns=["mannen", "vrouwen"]).head(3)
```

::: sas
`DROP mannen vrouwen;`
:::

# rename(): kolommen hernoemen

```python
gemeenten.rename(columns={"totaal": "bevolking"}).head(3)
```

::: usage
`{"oud": "nieuw"}` is een **woordenboek** (*dictionary*): elke oude naam wordt gekoppeld aan zijn nieuwe naam. Je kunt er meerdere hernoemen: `{"totaal": "bevolking", "gewest": "regio"}`.
:::

::: sas
`RENAME totaal = bevolking;`
:::

# Filteren en dan selecteren

De stappen volgen elkaar op: de gemeenten van de provincie Luik met meer dan 30 000 inwoners, enkel met hun naam en hun bevolking.

```python
(gemeenten
 .query("provincie == 'Luik' and totaal > 30000")
 [["gemeente", "totaal"]])
```

# Voorwaarden op tekst

`.str.startswith()` test het begin van een tekst, `.str.contains()` zoekt een stukje tekst. Ze werken in `query()` als een voorwaarde.

De gemeenten van het arrondissement Luik: hun NIS-code begint met `62`.

```python
gemeenten.query("nis_code.str.startswith('62')").shape
```

De gemeenten waarvan de naam « Sint » bevat:

```python
gemeenten.query("gemeente.str.contains('Sint')")[["gemeente", "provincie"]]
```

::: sas
`WHERE nis_code =: '62';` en `WHERE index(gemeente, 'Sint') > 0;`
:::
