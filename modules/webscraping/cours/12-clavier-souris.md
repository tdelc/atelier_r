---
titre: En dernier recours : simuler le clavier et la souris
resume: Quand même l'émulateur est bloqué : piloter le clavier et la souris de l'ordinateur avec rJava ; l'exemple de SNCF Connect, ses limites, et la conclusion du cours.
partie: Pour aller plus loin : les sites dynamiques
---

# Quand l'émulateur est bloqué

Certains sites détectent les navigateurs pilotés par un programme : en-têtes particuliers, empreinte de navigateur de test, rythme trop régulier. Ils bloquent l'accès, ou affichent un captcha. En décembre 2024, c'était le cas de **SNCF Connect**.

Dernier recours : ne plus piloter le navigateur, mais l'**ordinateur** lui-même, en simulant le clavier et la souris d'un humain. Le paquet **rJava** donne accès à la classe `Robot` de Java, faite pour cela.

```r norun
library(rJava)
library(clipr)              # pour lire le presse-papiers

.jinit()                                        # démarrer la machine virtuelle Java
jRobot <- .jnew("java/awt/Robot")               # le « robot » clavier-souris
.jcall(jRobot, , "setAutoDelay", as.integer(250))   # 250 ms entre deux actions
```

::: note
Le délai entre deux actions est essentiel : trop rapide, l'activité est signalée comme non humaine.
:::

# Des fonctions pour le clavier et la souris

Les fonctions de rJava sont peu commodes ; quelques fonctions personnalisées les rendent lisibles. Pour le clavier, une liste fait office de dictionnaire entre les caractères et les codes de touches Java :

```r norun
AutoDelay_base <- 250
AutoDelay_erase <- 10
AutoDelay_write <- 200

key_mapping <- list("A" = 65, "B" = 66, "C" = 67, "D" = 68, "E" = 69, "F" = 70,
                    # … jusqu'à "Z" = 90, puis les chiffres
                    "0" = 96, "1" = 97, "2" = 98, "/" = 47)

# Appuyer sur une touche, puis la relâcher
jrobot_keyboard <- function(key) {
  jRobot$keyPress(as.integer(key))
  jRobot$keyRelease(as.integer(key))
}
jrobot_enter <- function() { jrobot_keyboard(10); Sys.sleep(1) }

# Effacer : la touche « retour arrière », plusieurs fois, rapidement
jrobot_erase <- function(nb_erase) {
  jRobot$setAutoDelay(as.integer(AutoDelay_erase))
  for (k in 1:nb_erase) jrobot_keyboard(8)
  jRobot$setAutoDelay(as.integer(AutoDelay_base))
}

# Taper une phrase, caractère par caractère, à un rythme humain
send_sentence <- function(sentence) {
  jRobot$setAutoDelay(as.integer(AutoDelay_write))
  for (char in strsplit(toupper(sentence), NULL)[[1]]) {
    if (char %in% names(key_mapping)) jrobot_keyboard(key_mapping[[char]])
  }
  jRobot$setAutoDelay(as.integer(AutoDelay_base))
}
```

Pour la souris, on déplace le pointeur à des **coordonnées en pixels**, puis on clique :

```r norun
jrobot_mouseMove <- function(x, y) jRobot$mouseMove(as.integer(x), as.integer(y))

jrobot_click <- function(vitesse = 1) {
  jRobot$mousePress(as.integer(16))      # 16 = bouton gauche
  jRobot$mouseRelease(as.integer(16))
  Sys.sleep(vitesse)
}
```

::: piege
Les coordonnées sont **absolues** : elles dépendent de votre écran, de sa résolution, de la position de la fenêtre. Il faut les trouver par essais et erreurs, et elles ne fonctionneront pas sur un autre ordinateur.
:::

# L'exemple de SNCF Connect
format: slide

## 1. Préparer la fenêtre

Ouvrir le navigateur (double clic sur son icône), aller sur le site par un favori, accepter les cookies : chaque étape est un déplacement de souris et un clic, à des coordonnées précises.

![Un clic sur un favori pour atteindre le site](images/sncf_raccourci.png "Atteindre le site par un raccourci")

```r norun
jrobot_mouseMove(800, 40); jrobot_click(0.1); jrobot_click(0.1)   # ouvrir le navigateur
jrobot_mouseMove(450, 90); jrobot_click(); Sys.sleep(5)           # le favori du site
jrobot_mouseMove(1000, 800); jrobot_click()                       # accepter les cookies
```

---

## 2. Remplir la recherche

Villes de départ et d'arrivée, date, heure : cliquer dans le champ, effacer, taper, valider.

![Le choix de la date et de l'heure](images/sncf_date.png "Le choix de la date et de l'heure du voyage")

```r norun
jrobot_mouseMove(500, 310); jrobot_click(); jrobot_erase(15)
send_sentence(ville_depart); jrobot_enter()

jrobot_mouseMove(500, 360); jrobot_click(); jrobot_erase(15)
send_sentence(ville_arrivee); jrobot_enter()
```

::: notes
L'heure ne se tape pas : on la choisit par tranches de deux heures. Une petite fonction appuie sur « 4 » (la tranche la plus basse), puis sur la flèche du bas autant de fois que nécessaire.
:::

---

## 3. Récupérer le code source

R n'est plus relié au navigateur : on passe par la **console de développement** (touche F12), on copie le code de la page (« Copy outerHTML »), et on le lit depuis le presse-papiers.

![Copier le code source depuis la console de développement](images/sncf_outerhtml.png "Copier le code source de la page des résultats")

```r norun
jrobot_keyboard(123)                       # F12 : la console de développement
# … une série de clics jusqu'à « Copy outerHTML » …
my_data <- read_clip()
page_html <- read_html(paste(my_data, collapse = " "))
```

---

## 4. Extraire, comme d'habitude

![La liste des trajets et des prix](images/sncf_trajets.png "La page des trajets, à extraire avec les fonctions habituelles")

Une fois le code source récupéré, les fonctions de rvest s'appliquent comme sur n'importe quelle page.

# Une méthode fragile, à réserver aux cas désespérés

Cette méthode simule un humain au niveau du **système d'exploitation** : elle contourne la plupart des blocages, et permet d'agir sur des éléments absents du code source. Les captchas, eux, restent insolubles : il faut mettre le programme en pause le temps de les résoudre soi-même.

Mais elle est **non portable** et **fragile** : la moindre différence d'écran, de fenêtre ou de mise en page du site, et le script clique au mauvais endroit. Chaque étape demande des tests et des vérifications.

::: piege
À n'utiliser qu'en **dernier recours**, quand tout le reste a échoué, et pour une collecte limitée dans le temps. Dans tous les autres cas, préférez rvest, bien plus stable.
:::

# Conclusion
format: slide

## Ce que vous savez faire

::: incremental
- Lire le **code source** d'une page et y localiser une information avec les sélecteurs **CSS** et **XPath** ;
- extraire **textes**, **liens** et **tableaux** avec rvest ;
- extraire **par bloc**, pour des données cohérentes même quand une information manque ;
- **automatiser** avec des fonctions, des boucles et `map_df()` : des centaines de pages en quelques lignes ;
- recourir à l'**émulation** d'un navigateur, et en dernier recours au clavier et à la souris, pour les sites dynamiques.
:::

---

## Ce qu'il faut garder en tête

::: incremental
- Le webscraping s'inscrit dans un **cadre juridique et éthique** : accès licite, RGPD, serveurs ménagés, sources créditées ;
- le web **change** : les scripts sont à entretenir, et les données à **horodater** ;
- un tableau collecté n'est pas encore un tableau propre : prévoyez le **nettoyage**.
:::

::: centre
D'une page web à un tableau de données : à vous de jouer.
:::
