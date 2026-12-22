// ===========================================================================
// atelier.js — comportements côté navigateur : Viewer, « Copier », éditeur,
// diapositives et flèches du cours, progression (localStorage), langue, syllabus
// ===========================================================================

(function () {
  var KEY = "atelierR_progression_v1";

  // --- Viewer : le cadre prend la hauteur du tableau (load : phase de capture)
  function fitViewer(f) {
    try {
      var d = f.contentDocument;
      if (d && d.documentElement) f.style.height = (d.documentElement.scrollHeight + 2) + "px";
    } catch (err) {}
  }
  document.addEventListener("load", function (e) {
    if (e.target && e.target.classList && e.target.classList.contains("viewer-frame")) fitViewer(e.target);
  }, true);
  // un cadre affiché dans un onglet caché mesure 0 : on le remesure à l'affichage
  document.addEventListener("shown.bs.tab", function () {
    document.querySelectorAll(".viewer-frame").forEach(fitViewer);
  });
  window.addEventListener("resize", function () {
    document.querySelectorAll(".viewer-frame").forEach(fitViewer);
  });

  // --- Copier le code -------------------------------------------------------
  document.addEventListener("click", function (e) {
    var b = e.target.closest(".btn-copier");
    if (!b) return;
    var txt = b.getAttribute("data-code") || "";
    var done = function () {
      var T = function (k) { return (window.ATELIER_TXT || {})[k] || k; };
      b.classList.add("copied"); b.textContent = T("js.copie");
      setTimeout(function () { b.classList.remove("copied"); b.textContent = T("js.copier"); }, 1400);
    };
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(txt).then(done, function () {});
    } else {
      var ta = document.createElement("textarea");
      ta.value = txt; document.body.appendChild(ta); ta.select();
      try { document.execCommand("copy"); done(); } catch (err) {}
      document.body.removeChild(ta);
    }
  });

  // --- Exécuter : le code de l'éditeur part avec le clic ------------------
  function sendAce(btn) {
    var ed = ace.edit(btn.getAttribute("data-editor"));
    Shiny.setInputValue(btn.getAttribute("data-input"),
                        { code: ed.getValue(), ts: Date.now() }, { priority: "event" });
  }
  document.addEventListener("click", function (e) {
    var b = e.target.closest(".ace-send");
    if (b) sendAce(b);
  });
  // Ctrl + Entrée (ou Cmd + Entrée) dans un éditeur = bouton « Exécuter »
  document.addEventListener("keydown", function (e) {
    if (e.key !== "Enter" || !(e.ctrlKey || e.metaKey)) return;
    var ed = document.activeElement && document.activeElement.closest(".shiny-ace");
    if (!ed) return;
    var b = document.querySelector('.ace-send.ace-default[data-editor="' + ed.id + '"]');
    if (b) { e.preventDefault(); e.stopPropagation(); sendAce(b); }
  }, true);

  // --- Diapositives : les flèches parcourent les éléments « incremental », puis
  // les diapositives, puis les cartes
  function fragments(frame) {
    return frame ? frame.querySelectorAll(".callout-incremental li, .fragment") : [];
  }
  function deckShow(deck, i, step) {
    var frames = deck.querySelectorAll(".slide-frame"), n = frames.length;
    i = Math.max(1, Math.min(n, i));
    frames.forEach(function (f, k) { f.classList.toggle("active", k === i - 1); });
    var fr = fragments(frames[i - 1]);
    if (step === "all") step = fr.length;
    fr.forEach(function (el, k) { el.classList.add("fragment"); el.classList.toggle("visible", k < step); });
    deck.dataset.i = i; deck.dataset.step = step;
    var c = deck.querySelector(".slide-count"); if (c) c.textContent = i + " / " + n;
    var bar = deck.querySelector(".slide-bar-fill"); if (bar) bar.style.width = (100 * i / n) + "%";
    var p = deck.querySelector('[data-slide="prev"]'), s = deck.querySelector('[data-slide="next"]');
    if (p) p.disabled = (i === 1 && step === 0);
    if (s) s.disabled = (i === n && step >= fr.length);
    frames[i - 1].scrollTop = 0;
  }
  function deckState(deck) {
    if (!deck.dataset.i) deckShow(deck, 1, 0);
    return { i: +deck.dataset.i, step: +deck.dataset.step, n: deck.querySelectorAll(".slide-frame").length };
  }
  function deckNext(deck) {
    var st = deckState(deck);
    var fr = fragments(deck.querySelectorAll(".slide-frame")[st.i - 1]);
    if (st.step < fr.length) { deckShow(deck, st.i, st.step + 1); return true; }
    if (st.i < st.n) { deckShow(deck, st.i + 1, 0); return true; }
    return false;
  }
  function deckPrev(deck) {
    var st = deckState(deck);
    if (st.step > 0) { deckShow(deck, st.i, st.step - 1); return true; }
    if (st.i > 1) { deckShow(deck, st.i - 1, "all"); return true; }
    return false;
  }
  function deckFullscreen(deck) {
    if (document.fullscreenElement) document.exitFullscreen();
    else if (deck.requestFullscreen) { deck.requestFullscreen(); deck.focus(); }
  }

  $(document).on("click", "[data-slide]", function () {
    var deck = this.closest(".slide-deck"), a = this.getAttribute("data-slide");
    if (a === "next") deckNext(deck);
    else if (a === "prev") deckPrev(deck);
    else if (a === "notes") { deck.classList.toggle("show-notes"); this.classList.toggle("active"); }
    else if (a === "plein") deckFullscreen(deck);
  });
  // à l'affichage : première diapositive, ou dernière en revenant en arrière
  var depuisLaFin = false;
  $(document).on("click", "#cours-prev", function () { depuisLaFin = true; });
  $(document).on("shiny:value", function (e) {
    if (e.name !== "cours-card") return;
    var arriere = depuisLaFin; depuisLaFin = false;
    setTimeout(function () {
      document.querySelectorAll("#cours-card .slide-deck").forEach(function (d) {
        if (arriere) deckShow(d, d.querySelectorAll(".slide-frame").length, "all");
        else deckShow(d, 1, 0);
      });
    }, 0);
  });

  // --- Flèches du clavier dans le cours ----------------------------------------
  document.addEventListener("keydown", function (e) {
    var plein = document.fullscreenElement && document.fullscreenElement.classList.contains("slide-deck");
    var avant = e.key === "ArrowRight" || (plein && (e.key === " " || e.key === "PageDown"));
    var arriere = e.key === "ArrowLeft" || (plein && e.key === "PageUp");
    var lettre = (e.key === "f" || e.key === "F" || e.key === "n" || e.key === "N") && !e.ctrlKey && !e.metaKey;
    if (!avant && !arriere && !lettre) return;
    var tag = (document.activeElement && document.activeElement.tagName) || "";
    if (tag === "SUMMARY" && e.key === " ") return;   // Espace ouvre l'encadré masqué
    if (/INPUT|TEXTAREA|SELECT/.test(tag)) return;
    if (document.activeElement && document.activeElement.closest(".ace_editor")) return;
    if (document.querySelector(".tour-box") && document.querySelector(".tour-box").style.display === "block") return;
    if (document.querySelector(".modal.show")) return;
    var active = document.querySelector(".navbar .nav-link.active");
    if (!plein && (!active || active.getAttribute("data-value") !== "cours")) return;
    var deck = plein ? document.fullscreenElement : document.querySelector("#cours-card .slide-deck");
    if (lettre) {
      if (!deck) return;
      if (e.key === "f" || e.key === "F") deckFullscreen(deck);
      else deck.querySelector('[data-slide="notes"]').click();
      e.preventDefault(); return;
    }
    if (deck && (avant ? deckNext(deck) : deckPrev(deck))) { e.preventDefault(); return; }
    if (plein) return;                      // en plein écran, on reste dans le diaporama
    if (arriere) depuisLaFin = true;
    Shiny.setInputValue("cours_key", { dir: avant ? "next" : "prev", ts: Date.now() },
                        { priority: "event" });
  });

  // --- Thèmes rétractables des listes latérales -----------------------------------
  // Shiny redessine la liste à chaque choix : on lui rend les thèmes ouverts ou
  // fermés par l'étudiant. Un thème s'ouvre aussi quand on arrive dans une de ses
  // entrées (bouton « Leçon suivante », par exemple).
  var themes = {}, dernierActif = {};
  function cleTheme(d) { return d.closest(".side-list").dataset.liste + "|" + d.dataset.groupe; }
  function appliquerThemes(liste) {
    var arrivee = dernierActif[liste.dataset.liste] !== liste.dataset.actif;
    dernierActif[liste.dataset.liste] = liste.dataset.actif;
    liste.querySelectorAll("details.side-group").forEach(function (d) {
      var k = cleTheme(d);
      if (k in themes) d.open = themes[k];
      if (arrivee && d.querySelector(".side-item.active")) d.open = true;
      themes[k] = d.open;
    });
  }
  document.addEventListener("toggle", function (e) {
    if (e.target.matches && e.target.matches(".side-list details.side-group")) themes[cleTheme(e.target)] = e.target.open;
  }, true);
  $(function () {
    document.querySelectorAll("#cours-lessons, #decouverte-pistes, #exercices-liste").forEach(function (zone) {
      new MutationObserver(function () {
        var liste = zone.querySelector(".side-list");
        if (liste && !liste.dataset.pret) { liste.dataset.pret = "1"; appliquerThemes(liste); }
      }).observe(zone, { childList: true, subtree: true });
    });
  });

  // --- Progression des exercices -----------------------------------------------
  function readProgress() {
    try { return window.localStorage.getItem(KEY) || "{}"; } catch (err) { return "{}"; }
  }
  $(document).on("shiny:connected", function () {
    Shiny.setInputValue("progress_init", readProgress());
    Shiny.addCustomMessageHandler("atelier_save_progress", function (json) {
      try { window.localStorage.setItem(KEY, json); } catch (err) {}
    });
  });
})();

// --- Langue : la dernière choisie est retenue dans ce navigateur -------------
(function () {
  var KEY = "atelierR_langue";
  var params = new URLSearchParams(window.location.search);
  try {
    if (params.has("lang")) window.localStorage.setItem(KEY, params.get("lang"));
    else {
      var l = window.localStorage.getItem(KEY);
      if (l && l !== "fr") { params.set("lang", l); window.location.replace("?" + params.toString()); }
    }
  } catch (err) {}
})();

// --- Syllabus : résultats Python, tableaux et images intégrés, puis fichier --
(function () {
  var T = function (k) { return (window.ATELIER_TXT || {})[k] || k; };
  function statut(txt) {
    var el = document.getElementById("syllabus-status");
    if (!el) {
      el = document.createElement("div");
      el.id = "syllabus-status"; el.className = "py-status";
      document.body.appendChild(el);
    }
    el.textContent = txt || "";
    el.style.display = txt ? "block" : "none";
  }
  function versDataUrl(url) {
    return fetch(url).then(function (r) { return r.ok ? r.blob() : null; }).then(function (b) {
      return b && new Promise(function (ok) {
        var fr = new FileReader(); fr.onload = function () { ok(fr.result); }; fr.readAsDataURL(b);
      });
    }).catch(function () { return null; });
  }
  async function syllabus(doc) {
    var py = doc.py || [];
    for (var i = 0; i < py.length; i++) {
      statut(T("js.syllabus_python").replace("{i}", i + 1).replace("{n}", py.length));
      await window.AtelierPy.runChunks(py[i]);
    }
    statut(T("js.syllabus_images"));
    var d = new DOMParser().parseFromString(doc.html, "text/html");
    d.querySelectorAll(".py-out[data-key]").forEach(function (el) {
      var r = window.AtelierPy ? window.AtelierPy.resultats(el.dataset.key)[+el.dataset.idx] : undefined;
      el.innerHTML = r || "";
      el.removeAttribute("data-key"); el.removeAttribute("data-idx");
    });
    // un tableau gt s'affiche dans un cadre dont la hauteur se mesure à l'écran :
    // dans le fichier, son contenu est recopié tel quel
    d.querySelectorAll("iframe.viewer-frame").forEach(function (f) {
      var page = new DOMParser().parseFromString(f.getAttribute("srcdoc") || "", "text/html");
      var div = d.createElement("div");
      div.className = "code-viewer-inline";
      div.innerHTML = page.body.innerHTML;
      f.replaceWith(div);
    });
    var images = Array.prototype.filter.call(d.querySelectorAll("img"), function (im) {
      var s = im.getAttribute("src") || "";
      return s && !/^(data:|https?:)/.test(s);
    });
    await Promise.all(images.map(function (im) {
      return versDataUrl(im.getAttribute("src")).then(function (u) { if (u) im.setAttribute("src", u); });
    }));
    var a = document.createElement("a");
    a.href = URL.createObjectURL(new Blob(["<!DOCTYPE html>\n" + d.documentElement.outerHTML],
                                          { type: "text/html;charset=utf-8" }));
    a.download = doc.fichier;
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(function () { URL.revokeObjectURL(a.href); }, 60000);
    statut(T("js.syllabus_pret"));
    setTimeout(function () { statut(""); }, 6000);
  }
  var pret = false;
  $(document).on("shiny:connected", function () {
    if (pret) return;
    pret = true;
    Shiny.addCustomMessageHandler("atelier_syllabus", function (doc) {
      syllabus(doc).catch(function (e) { statut(e.message); setTimeout(function () { statut(""); }, 8000); });
    });
  });
})();
