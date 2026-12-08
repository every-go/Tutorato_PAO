#import "@preview/polylux:0.4.0": *
#import "./../unipd.typ": *
#show: unipd-theme.with(palette: (..unipd-palette, font: "Noto Sans"))

#title-slide(
  authors: "Matteo Mazzaretto",
  title: "Tutorato 8 - Esercizi Extra",
  date: "11 dicembre 2026",
)

// Blocco di codice allineato a sinistra e con dimensione ridotta
#let code(body, size: 0.8em) = {
  show raw: set text(size: size)
  align(left, body)
}

// Opzioni a crocette
#let opts(..items) = {
  for (i, t) in items.pos().enumerate() [
    *#numbering("A)", i + 1)* #t \
  ]
}

#filled-slide()[
  3 appello 2025-26
]

#slide(title: "Crocette")[
  #text(size: 0.8em)[
    *1.* Quali delle seguenti affermazioni sul distruttore sono corrette?\ \
    #opts(
      [Il distruttore virtuale impedisce l'ereditarietà],
      [Il distruttore può essere marcato virtuale],
      [Il distruttore deve sempre essere ridefinito],
      [Il distruttore può sollevare eccezioni],
      [Il distruttore può essere sovraccaricato]
    )
    \
    *2.* Quali delle seguenti affermazioni su un riferimento sono corrette?\ \
    #opts(
      [Può essere un campo dati],
      [Può essere nullo],
      [Può essere costante],
      [Può essere dichiarato senza inizializzazione],
      [È sempre allocato dinamicamente]
    )
  ]
]

#slide(title: "Soluzioni")[
  *1 -> B, D*: NB con eccezione nel distruttore chiamerà sempre terminate(): ` warning: 'throw' will always call 'terminate'` \ \
  *2 -> A, C*
]

#slide(title: "Crocette")[
  #text(size: 0.8em)[
    *3.* Quali delle seguenti affermazioni su vtable sono corrette?\
    #opts(
      [Contiene i puntatori a tutti i metodi virtuali della classe],
      [Contiene i puntatori a tutti i metodi della classe],
      [È condivisa da tutte le classi],
      [Ogni oggetto di una classe polimorfa contiene un puntatore alla vtable],
      [Supporta il meccanismo di dispatch dinamico]
    )
    \
    *4.* Nell'ereditarietà multipla:\
    #opts(
      [Tutte le classi base devono essere astratte],
      [Non si possono definire distruttori virtuali],
      [L'ereditarietà virtuale risolve il problema del diamond],
      [Tutte le classi base devono essere virtuali],
      [Non è possibile usare dynamic_cast]
    )
  ]
]

#slide(title: "Soluzioni")[
  *3 -> A, D, E* \ \
  *4 -> C*
]

#slide(title: "Cosa stampa")[
  #grid(
    columns: (auto, auto),
    [
      #image("images/cosa_stampa_3_appello_1.png")
    ],
    [
      #image("images/cosa_stampa_3_appello_2.png")
    ]
  )
]

#slide()[
  `
  A* p1 = new E();
  B* p2 = new E();
  C* p3 = new E();
  A* p4 = new D();
  const A* p5 = new D();
  A* p6 = new C();
  const E* p7 = new E();`
  #image("images/cosa_stampa_3_appello_3.png", height: 45%)
]

#slide(title: "Soluzione")[
  #table(
    columns: (auto, auto),
    [p1->p();], [A::p E::f D::g C::g E::g2],
    [(p2->f())->g();], [E::f B::g],
    [(dynamic_cast\<B\*>(p1))->g();], [B::g],
    [p2->q();], [D::q E::g2],
    [p3->g();], [D::g C::g E::g2],
    [p4->p();], [A::p D::f D::g C::g C::g2],
    [p4->q();], [NON COMPILA],
    [dynamic_cast\<B&\>(\*p4).q();], [D::q C::g2],
    [const_cast\<A&\>(\*p5).f();], [D::f],
    [(dynamic_cast\<const C\*>(p5))->p();], [NON COMPILA],
    [p6->g();], [C::g C::g2],
    [new E(\*p7);], [Ac B C Dc],
    [delete p1;], [~A],
  )
]

#slide(title: "Funzione")[
  Si assumano le seguenti specifiche riguardanti una libreria grafica:
  - Widget è la classe base di tutte le classi GUI della libreria grafica.
  - La classe Widget ha il distruttore virtuale.
  - La classe Widget rende disponibile un metodo virtuale `Size sizeHint() const`. È disponibile l'operatore esterno di uguaglianza `bool operator==(const Size&, const Size&)`.
  - La classe Widget rende disponibile un metodo virtuale di clonazione `Widget* clone()` con l'usuale contratto di "costruttore di copia polimorfo".
  - La classe AbstractButton deriva direttamente e pubblicamente da Widget ed è la classe base astratta di tutti i button widgets.
]

#slide()[
  - Le classi CheckBox e PushButton derivano direttamente e pubblicamente da AbstractButton.
  - La classe AbstractSlider deriva direttamente e pubblicamente da Widget ed è la classe base astratta di tutti i slider widgets.
  - Le classi ScrollBar e Slider derivano direttamente e pubblicamente da AbstractSlider.]

#slide()[
  #text(size: 20pt)[
    Definire una funzione `vector<AbstractButton*> Fun(list<Widget*>& lst, const Size& sz, vector<const Widget*>& w)` con il seguente comportamento: in ogni invocazione Fun(lst, sz, w), per ogni puntatore p elemento della lista lst:
    + se p non è nullo e \*p ha una dimensione raccomandata uguale a sz allora inserisce nel vector w un puntatore ad una copia di \*p;
    + se p non è nullo, \*p non è uno slider widget e ha una dimensione raccomandata uguale a sz allora rimuove dalla lista lst il puntatore p e dealloca l'oggetto \*p;
    + se p non è nullo, p non è stato rimosso al precedente punto (b) e \*p è un CheckBox oppure un PushButton allora rimuove dalla lista lst il puntatore p e lo inserisce nel vector di AbstractButton\* che la funzione deve ritornare.
    La funzione infine ritorna il vector di AbstractButton\* popolato come specificato al punto (3).
  ]
]

#slide(title: "Soluzione")[
  #text(size: 0.462em)[
    ```cpp
    vector<AbstractButton*> Fun(list<Widget*>& lst, const Size& sz, vector<const Widget*>& w) {
      vector<AbstractButton*> result;

      // Iteriamo con un iteratore esplicito perché dobbiamo rimuovere elementi dalla lista
      for (auto it = lst.begin(); it != lst.end(); /* incremento gestito internamente */) {
          Widget* p = *it;

          if (p == nullptr) {
              ++it;  // puntatore nullo: non facciamo nulla, passiamo avanti
              continue;
          }

          // Caso (1)
          if (p->sizeHint() == sz) {
              w.push_back(p->clone());
          }

          // Caso (2)
          if (dynamic_cast<AbstractSlider*>(p) == nullptr && p->sizeHint() == sz) {
              delete p;                  // dealloca l'oggetto (distruttore virtuale)
              it = lst.erase(it);        // rimuove il puntatore dalla lista
              continue;
          }

          // Caso (3)
          if (dynamic_cast<CheckBox*>(p) != nullptr ||
              dynamic_cast<PushButton*>(p) != nullptr) {
              AbstractButton* ab = static_cast<AbstractButton*>(p)
              result.push_back(ab);
              it = lst.erase(it);
              continue;
          }
          // Altrimenti: nessuna azione, passa al prossimo
          ++it;
      }

      return result;
    }
    ```
  ]
]

#slide(title: "Soluzione (leggermente più corta)")[
  #text(size: 0.5em)[
    ```cpp
    vector<AbstractButton*> Fun(list<Widget*>& lst, const Size& sz, vector<const Widget*>& w) {
      vector<AbstractButton*> result;

      // Iteriamo con un iteratore esplicito perché dobbiamo rimuovere elementi dalla lista
      for (auto it = lst.begin(); it != lst.end(); /* incremento gestito internamente */) {
          Widget* p = *it;

          if (p){
            // Caso (1)
            if (p->sizeHint() == sz) {
                w.push_back(p->clone());
            }

            // Caso (2)
            if (!(dynamic_cast<AbstractSlider*>(p)) && p->sizeHint() == sz) {
                delete p;                  // dealloca l'oggetto (distruttore virtuale)
                it = lst.erase(it);        // rimuove il puntatore dalla lista
                continue;
            }

            // Caso (3)
            if (dynamic_cast<CheckBox*>(p) ||
                dynamic_cast<PushButton*>(p)) {
                result.push_back(static_cast<AbstractButton*>(p));
                it = lst.erase(it);
                continue;
            }
          }
          // Altrimenti: nessuna azione, passa al prossimo
          ++it;
      }

      return result;
    }
    ```
  ]
]