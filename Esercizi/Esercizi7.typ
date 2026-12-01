#import "@preview/polylux:0.4.0": *
#import "./../unipd.typ": *
#show: unipd-theme.with(palette: (..unipd-palette, font: "Noto Sans"))

#title-slide(
  authors: "Matteo Mazzaretto",
  title: "Tutorato 7 - Esercizi Extra",
  date: "1 dicembre 2026",
)

// Blocco di codice allineato a sinistra e con dimensione ridotta
#let code(body, size: 0.8em) = {
  show raw: set text(size: size)
  align(left, body)
}

// Opzioni a crocette: A) B) C)
#let opts(..items) = {
  for (i, t) in items.pos().enumerate() [
    *#numbering("A)", i + 1)* #t \
  ]
}

// ---------- Codice degli esercizi "cosa stampa" ----------

// Cosa stampa 1: costruzione con basi virtuali (chi inizializza la base virtuale)
#let x1a = ```cpp
class A {
public:
  A() {cout << "A0 ";}
  A(int x) {cout << "A" << x << " ";}
};
class B: virtual public A {
public:
  B(): A(1) {cout << "B0 ";}
  B(int n): A(n) {cout << "B1 ";}
};
class C: virtual public A {
public:
  C(): A(2) {cout << "C0 ";}
};
```

#let x1b = ```cpp
class D: public B, public C {
public:
  D() {cout << "D0 ";}
  D(int n): C(), B(n), A(n+10)
    {cout << "D1 ";}
};
class E: public D {
public:
  E(): A(5), D(3) {cout << "E ";}
};
int main() {
  D d; cout << "UNO\n";
  D e(3); cout << "DUE\n";
  C c; cout << "TRE\n";
  E f; cout << "QUATTRO\n";
}
```

// Cosa stampa 2: distruzione con basi virtuali e distruttore virtuale
#let x2a = ```cpp
class Z {
public:
  Z(int n) {cout << "Z" << n << " ";}
  ~Z() {cout << "~Z ";}
};
class A {
public:
  A() {cout << "A ";}
  virtual ~A() {cout << "~A ";}
};
class B: virtual public A {
  Z z;
public:
  B(): z(1) {cout << "B ";}
  ~B() {cout << "~B ";}
};
class C: virtual public A {
public:
  C() {cout << "C ";}
  ~C() {cout << "~C ";}
};
```

#let x2b = ```cpp
class D: public B, public C {
  Z z;
public:
  D(): z(2) {cout << "D ";}
  ~D() {cout << "~D ";}
};
int main() {
  {
    C c; D d; cout << "UNO\n";
  }
  cout << "DUE\n";
  A* p = new D; cout << "TRE\n";
  delete p; cout << "QUATTRO\n";
}
```

// Cosa stampa 3: metodi virtuali con base virtuale (costruttori, distruttori, final overrider)
#let x3a = ```cpp
class A {
public:
  virtual void f() {cout << "A::f ";}
  virtual void g() {cout << "A::g ";}
  void h() {cout << "A::h "; f();}
  A() {cout << "A() "; f();}
  virtual ~A() {cout << "~A "; f();}
};
class B: virtual public A {
public:
  void f() {cout << "B::f ";}
  B() {cout << "B() "; f();}
  ~B() {cout << "~B "; f();}
};
class C: virtual public A {
public:
  void g() {cout << "C::g ";}
  C() {cout << "C() "; g();}
  ~C() {cout << "~C "; g();}
};
```

#let x3b = ```cpp
class D: public B, public C {
public:
  void f() {cout << "D::f ";}
  D() {cout << "D() "; f(); g();}
  ~D() {cout << "~D ";}
};
int main() {
  D d; cout << "UNO\n";
  A* p = &d;
  p->f(); p->g(); cout << "DUE\n";
  p->h(); cout << "TRE\n";
  C* q = &d;
  q->g(); q->h(); cout << "QUATTRO\n";
  B b; b.h(); cout << "CINQUE\n";
}
```

// =====================================================
// EXTRA 1: crocette (SOLID: Liskov e Dependency Inversion)
// =====================================================
#slide(title: "Extra 1: crocette")[
  #text(size: 0.8em)[
    *1.* `Uccello` ha `virtual void vola()`. `Pinguino` deriva da `Uccello` e in `vola()` lancia un'eccezione. Il codice compila, ma quale principio SOLID viene violato?\
    #opts(
      [Open/Closed],
      [Liskov Substitution],
      [Dependency Inversion],
    )
    \
    *2.* La classe `Report` ha un campo `FilePDF f;` e chiama `f.salva()`. Per rispettare il Dependency Inversion Principle:\
    #opts(
      [si dichiara `salva()` come metodo statico],
      [si dichiara `Report` amica di `FilePDF`],
      [`Report` dipende da una classe base astratta `Salvatore`, da cui deriva `FilePDF`],
    )
  ]
]

#slide(title: "Extra 1: soluzione")[
  #text(size: 0.85em)[
    *1 → B.* Un `Pinguino` non può sostituire un `Uccello`: chi usa un `Uccello*` si aspetta che `vola()` funzioni, e la derivata non rispetta questo contratto. La violazione del Liskov Substitution Principle non è un errore del compilatore, ma di progettazione. Si risolve cambiando la gerarchia (per esempio una classe `UccelloVolatore` che aggiunge `vola()`).\ \
    *2 → C.* Il modulo di alto livello (`Report`) e il dettaglio (`FilePDF`) devono dipendere entrambi da un'astrazione. `Report` userà un `Salvatore*` o un `Salvatore&` (non un oggetto per valore: la classe è astratta). Le altre due scelte non cambiano da chi `Report` dipende: restano legate a `FilePDF`.
  ]
]

// =====================================================
// EXTRA 2: crocette (I/O: stato dello stream)
// =====================================================
#slide(title: "Extra 2: crocette")[
  #text(size: 0.8em)[
    *1.* Dopo `int x; cin >> x;` con l'input `abc`, lo stato di `cin` è:\
    #opts(
      [`fail()` vero e `bad()` falso],
      [`fail()` e `bad()` veri],
      [solo `eof()` vero],
    )
    \
    *2.* `cin` è nello stato `failbit`. Cosa fa `cin.get(c)` se invocata *senza* chiamare prima `clear()`?\
    #opts(
      [legge comunque il prossimo carattere],
      [non legge nulla e `c` non cambia],
      [riporta automaticamente lo stato a `goodbit`],
    )
  ]
]

#slide(title: "Extra 2: soluzione")[
  #text(size: 0.85em)[
    *1 → A.* La lettura fallisce perché `a` non è un `int`: si accende `failbit`, ma non c'è perdita di dati (quindi `bad()` è falso) e l'input non è finito (`eof()` è falso). Il carattere `a` *non viene consumato*: per questo, dopo `clear()`, bisogna anche svuotare il buffer, altrimenti il successivo `cin >> x` fallisce di nuovo sullo stesso carattere.\ \
    *2 → B.* Uno stream con un bit di errore acceso ignora le operazioni di input: `get(c)` non estrae niente e `c` resta com'era. È per questo che nella gestione degli errori `clear()` va chiamata *prima* di svuotare il buffer con `get`.
  ]
]

// =====================================================
// EXTRA 3: crocette (I/O: gerarchia e lettura)
// =====================================================
#slide(title: "Extra 3: crocette")[
  #text(size: 0.8em)[
    *1.* Perché `istream` e `ostream` derivano *virtualmente* da `ios`?\
    #opts(
      [perché `ios` è una classe astratta],
      [perché `iostream` deriva da entrambe],
      [perché altrimenti non si potrebbe ridefinire `operator>>`],
    )
    \
    *2.* Lo stream contiene due spazi seguiti da `7`, e `c` è un `char`. Quale affermazione è vera?\
    #opts(
      [`cin >> c` legge `' '` e `cin.get(c)` legge `'7'`],
      [`cin >> c` legge `'7'` e `cin.get(c)` legge `' '`],
      [entrambe leggono `'7'`],
    )
  ]
]

#slide(title: "Extra 3: soluzione")[
  #text(size: 0.85em)[
    *1 → B.* È il problema del diamante: `iostream` deriva da `istream` e `ostream`, che a loro volta derivano da `ios`. Senza `virtual` ci sarebbero *due* sottooggetti `ios` (due stati diversi) e `s.good()` sarebbe ambiguo. `ios` non è astratta (non ha metodi virtuali puri), e `operator>>` non c'entra con la derivazione virtuale.\ \
    *2 → B.* `operator>>` è un input *formattato*: ignora le spaziature che precedono il valore, quindi legge `7`. `get(c)` è un input *non formattato*: preleva qualunque carattere, compreso lo spazio.
  ]
]

// =====================================================
// EXTRA 4: cosa stampa (costruzione con basi virtuali)
// =====================================================
#slide(title: "Extra 4: cosa stampa?")[
  #grid(
    columns: (50%, 48%),
    column-gutter: 2%,
    [#code(x1a, size: 0.6em)],
    [#code(x1b, size: 0.6em)],
  )
]

#slide(title: "Extra 4: soluzione")[
  #grid(
    columns: (30%, 66%),
    column-gutter: 4%,
    [
      *Output:*
      #code(size: 0.6em)[
        ```text
        A0 B0 C0 D0 UNO
        A13 B1 C0 D1 DUE
        A2 C0 TRE
        A5 B1 C0 D1 E QUATTRO
        ```
      ]
    ],
    [
      #text(size: 0.75em)[
        - *UNO*, `D d`: la base virtuale `A` viene costruita per prima e la inizializza la classe *più derivata*, cioè `D`. `D()` non nomina `A`, quindi parte `A()`: `A0`. Gli inizializzatori `A(1)` di `B()` e `A(2)` di `C()` vengono *ignorati*. Poi `B0 C0` (ordine di dichiarazione) e `D0`
        - *DUE*, `D e(3)`: l'ordine della lista `C(), B(n), A(n+10)` non conta. Prima la base virtuale: `A(13)`. Poi `B(3)`, che stampa `B1` (il suo `A(n)` è ignorato), poi `C()`: `C0`. Infine `D1`
        - *TRE*, `C c`: stavolta `C` è la classe più derivata, quindi il suo `A(2)` viene usato: `A2 C0`
        - *QUATTRO*, `E f`: la più derivata è `E`, che inizializza `A(5)`. Il `D(3)` costruisce `B(3)` e `C()`, ma il suo `A(13)` è ignorato: `A5 B1 C0 D1 E`
      ]
    ],
  )
]

// =====================================================
// EXTRA 5: cosa stampa (distruzione con basi virtuali)
// =====================================================
#slide(title: "Extra 5: cosa stampa?")[
  #grid(
    columns: (50%, 48%),
    column-gutter: 2%,
    [#code(x2a, size: 0.5em)],
    [#code(x2b, size: 0.55em)],
  )
]

#slide(title: "Extra 5: soluzione")[
  #code(size: 0.55em)[
    ```text
    A C A Z1 B C Z2 D UNO
    ~D ~Z ~C ~B ~Z ~A ~C ~A DUE
    A Z1 B C Z2 D TRE
    ~D ~Z ~C ~B ~Z ~A QUATTRO
    ```
  ]
  #text(size: 0.65em)[
    - *UNO*, `C c; D d;`: `c` è un `C` a sé: `A C`. Per `d`: prima la base virtuale `A`, poi `B` (prima il suo campo `z(1)`: `Z1`, poi il corpo: `B`), poi `C`, poi il campo `z(2)` di `D` (`Z2`) e il corpo `D`
    - *DUE*, fine del blocco: gli oggetti si distruggono in ordine inverso, quindi prima `d`, poi `c`. Per `d` l'ordine è l'inverso della costruzione: `~D`, il campo di `D` (`~Z`), `~C`, `~B` e il suo campo (`~Z`), e per ultima la base virtuale `~A`, che esiste una sola volta. Poi `c`: `~C ~A`
    - *TRE*, `new D`: stessa costruzione di `d`
    - *QUATTRO*, `delete p` con `p` di tipo `A*`: `~A` è virtuale, quindi parte `~D` e poi tutta la catena come per `d`. Senza `virtual` su `~A` sarebbe comportamento indefinito
  ]
]

// =====================================================
// EXTRA 6: cosa stampa (metodi virtuali con base virtuale)
// =====================================================
#slide(title: "Extra 6: cosa stampa?")[
  #grid(
    columns: (50%, 48%),
    column-gutter: 2%,
    [#code(x3a, size: 0.5em)],
    [#code(x3b, size: 0.55em)],
  )
]

#slide(title: "Extra 6: soluzione")[
  #code(size: 0.55em)[
    ```text
    A() A::f B() B::f C() C::g D() D::f C::g UNO
    D::f C::g DUE
    A::h D::f TRE
    C::g A::h D::f QUATTRO
    A() A::f B() B::f A::h B::f CINQUE
    ~B B::f ~A A::f ~D ~C C::g ~B B::f ~A A::f
    ```
  ]
  #text(size: 0.6em)[
    - *UNO*, `D d`: prima `A()`, e lì il tipo dinamico è ancora `A`: `A::f`. In `B()` il tipo dinamico è `B`: `B::f`. In `C()`: `C::g`. In `D()`: `f()` è `D::f` e `g()` è `C::g`
    - `C::g` è l'unico final overrider di `g` in `D`, anche se `B` non lo ridefinisce: con `A` virtuale c'è un solo `A`, quindi `D` non deve ridefinire `g`
    - *DUE*, `p->f(); p->g()`: dispatch dinamico su un oggetto `D`: `D::f` e `C::g`
    - *TRE*, `p->h()`: `h` non è virtuale, quindi `A::h`, ma `f()` al suo interno è virtuale: `D::f`
    - *QUATTRO*, `q->g(); q->h()`: `C::g`; poi `A::h` e `D::f`, anche se `C` non ridefinisce `f`: conta l'oggetto reale, che è un `D`
    - *CINQUE*, `B b; b.h()`: `A() A::f B() B::f`, poi `A::h` e `B::f`, perché `b` è un `B`
    - Ultima riga, fine del `main`: si distrugge prima `b` poi `d`. Nei distruttori il tipo dinamico "si restringe": per `b`, `~B B::f ~A A::f`. Per `d`: `~D`, `~C C::g`, `~B B::f` (qui l'oggetto è già solo un `B`, non `D::f`), `~A A::f`
  ]
]
