#import "@preview/polylux:0.4.0": *
#import "./../unipd.typ": *
#import "@preview/fletcher:0.5.8": diagram, node, edge
#show: unipd-theme.with(palette: (..unipd-palette, font: "Noto Sans"))

#show raw.where(block: true, lang: none): it => raw(it.text, lang: "cpp", block: true)
#show raw.where(lang: "cpp"): set text(size: 0.65em)
#let size(s, body) = {
  show raw: set text(size: s)
  body
}

#title-slide(
  authors: "Matteo Mazzaretto",
  title: "Tutorato 7",
  date: "1 dicembre 2026",
)

#filled-slide[
  I principi SOLID
]

#slide(title: "Perché?")[
  SOLID indica le principali regole e buone prassi da seguire mentre si progetta la struttura di una classe, e aiutano a capire la necessità di seguire dei modelli consolidati nel processo di progettazione del software.\ \
  Lo scopo:\ \
  #quote(
    "Definire codice comprensibile, leggibile, mantenibile, estendibile e testabile sul quale molti sviluppatori possano lavorare collaborativamente."
  )
]

#slide(title: "S")[
  *Single Responsibility Principle*\
  Una classe dovrebbe avere *una ed una sola* ragione per cambiare.\
  Esempio:
  ```cpp
  class Studente{
    ...
  };
  ```
  dovrà cambiare solamente quando l'interazione di uno Studente con il resto del programma cambia.
]

#slide(title: "O")[
  *Open/Closed Principle*\
  Le entità software (classi, moduli, funzioni) devono essere *aperte all'estensione*, ma *chiuse alla modifica*.\
  In pratica: si aggiungono nuovi comportamenti tramite ereditarietà o polimorfismo senza toccare codice esistente già testato.
]

#slide()[
  ```cpp
  class Forma {
  public:
    virtual ~Forma() = default;
    virtual double area() const = 0;
  };

  class Cerchio : public Forma {
    double r;
  public:
    explicit Cerchio(double r) : r(r) {}
    double area() const override { return 3.14159 * r * r; }
  };

  // Aggiungere Rettangolo non richiede di modificare areaTotale()
  double areaTotale(const std::vector<const Forma*>& forme) {
    double tot = 0.0;
    for (const auto* f : forme) tot += f->area();
    return tot;
  }
  ```
]

#slide(title: "L")[
  *Liskov Substitution Principle*

  Gli oggetti di una classe derivata devono poter sostituire oggetti della classe base senza alterare la correttezza del programma.

  Non basta che compili: le precondizioni non vanno rafforzate e le postcondizioni / invarianti vanno rispettati.
]

#slide()[
  ```cpp
  class Rettangolo {
    public:
      virtual void setLarghezza(int w) { larghezza = w; }
      virtual void setAltezza(int h) { altezza = h; }
      virtual int area() const { return larghezza * altezza; }
    protected:
      int larghezza = 0, altezza = 0;
  };

  // Un Quadrato che forza larghezza == altezza rompe chi si aspetta
  // che setLarghezza() lasci invariata l'altezza.
  class Quadrato : public Rettangolo {
    public:
      void setLarghezza(int w) override { larghezza = altezza = w; }
      void setAltezza(int h) override { larghezza = altezza = h; }
  };
  ```
]

#slide(title: "I")[
  *Interface Segregation Principle*

  Non si dovrebbe essere costretti a dipendere da interfacce che non si usano.

  Meglio tante interfacce piccole e specifiche (in C++, classi astratte) piuttosto che un'unica interfaccia "monolitica".
]

#slide()[
  ```cpp
  class Stampabile {
    public:
      virtual ~Stampabile() = default;
      virtual void stampa() const = 0;
  };

  class Scansionabile {
    public:
      virtual ~Scansionabile() = default;
      virtual void scansiona() const = 0;
  };

  // Una stampante base implementa solo Stampabile
  class StampanteSemplice : public Stampabile {
    public:
      void stampa() const override { /* ... */ }
  };
  ```
]

#slide(title: "D")[
  *Dependency Inversion Principle*\
  Le parti principali del programma non devono dipendere direttamente dai dettagli tecnici: *entrambi devono dipendere da una classe base astratta*.\
  - *Sbagliato:* `Ordine` usa direttamente `Email`
  - *Corretto:* `Ordine` usa `Notificatore*`, e `Email` *eredita* da `Notificatore`
]

#slide()[
  ```cpp
  class Notificatore {
    public:
      virtual ~Notificatore() = default;
      virtual void invia(const std::string& msg) const = 0;
  };

  class Email : public Notificatore {
    public:
      void invia(const std::string& msg) const override {
        // invio tramite email
      }
  };

  class Ordine {
    Notificatore* notif; // dipende dalla classe base, non da Email
    public:
      explicit Ordine(Notificatore* n) : notif(n) {}
      void conferma() const {
        notif->invia("Ordine confermato");
      }
  };
  ```
]

#filled-slide()[
  Ereditarietà multipla
]

#slide(title: "Quando avviene?")[
  Avviene quando una classe può essere derivata da più di una classe base.\
  Esempio:
  ```cpp
  class Instagram : public Direct, public Reel {
    ...
    public:
      Instagram() : Direct(), Reel() {}
  };
  ```
  L'ordine di costruzione dell'oggetto Instagram sarà:
  + Costruzione delle classi base (in ordine sinistra -> destra)
  + Lista d'inizializzazione campi propri (nell'ordine di definizione)
  + Corpo costruttore
]

#slide(title: "Ambiguità")[
  #grid(
    columns: (50%, 50%),
    [
      ```cpp
      class Direct{
        public:
          void invia() {}
      };
      ```
    ],
    [
      ```cpp
      class Reel{
        public:
          void invia() {}
      };
      ```
    ]
  )
  ```cpp
  int main(){
    Instagram i;
    i.invia();       //che metodo chiama?
  }
  ```
  *Errore di compilazione*, sia nel caso con stesso identico nome e stessi argomenti, sia nel caso di segnatura diversa ma stesso nome.\
  Esempio: con `void invia()` e `void invia(int x)` si avrebbe lo stesso un errore di compilazione nel main, anche specificando `i.invia(2)`.
]

#slide(title: "Come si risolve?")[
  + Operatore di scoping
  + Ridefinizione del metodo (o dei metodi)

  Esempio:
  ```cpp
  class Instagram : public Direct, public Reel {
    public:
      void invia() {
        Direct::invia();
        Reel::invia();
      }
  };
  ```
]

#slide(title: "Problema del diamante")[
  - Una classe deriva da *due classi base*, che a loro volta derivano dalla *stessa superclasse*.
  - Un oggetto della classe derivata contiene *due sottooggetti* della superclasse comune.
  - Conseguenze:
    - *ambiguità*: l'accesso a un membro della superclasse non compila senza qualificarlo
    - *duplicazione* dei dati, con possibile stato incoerente
]

#slide(title: "Come risolvere")[
  Lo scopo è quello di avere un unico sottooggetto.\
  Si può ottenere con la _derivazione virtuale_, tramite la keyword _virtual_ che è quindi ora sovraccaricata da un doppio significato.
]

#slide()[
  #text(size: 0.85em)[
    #grid(
      columns: (60%, 40%),

      // Gerarchia di classi
      diagram(
        node-stroke: 1pt,
        node-corner-radius: 4pt,
        node-inset: 8pt,
        spacing: (28pt, 36pt),

        node((1, 0), [`Animale`]),
        node((0, 1), [`Mammifero`]),
        node((2, 1), [`Alato`]),
        node((1, 2), [`Pipistrello`]),

        edge((0, 1), (1, 0), "-|>", label: [`virtual`], label-side: left),
        edge((2, 1), (1, 0), "-|>", label: [`virtual`], label-side: right),
        edge((1, 2), (0, 1), "-|>"),
        edge((1, 2), (2, 1), "-|>"),
      ),

      // Codice
      [
        ```cpp
        class Animale {
          public:
            int eta;
        };

        // Senza virtual: due copie di Animale
        // in Pipistrello -> `p.eta` è ambiguo
        class Mammifero : virtual public Animale {};
        class Alato     : virtual public Animale {};

        class Pipistrello : public Mammifero, public Alato {};

        int main() {
          Pipistrello p;
          p.eta = 3; // OK: una sola copia
        }
        ```
      ],
    )

    - *Problema:* senza ereditarietà virtuale, `Pipistrello` contiene *due* sotto-oggetti `Animale`.
    - *Soluzione:* `virtual` fa condividere un'unica istanza della classe base.
    - Animale è *classe base virtuale*
  ]
]

#slide(title: "Ridefinizione obbligatoria")[
  ```cpp
  class A{
    public:
      virtual void print() = 0;
  };

  class B : virtual public A {
    public:
      void print() override { cout << "B";}
  };

  class C : virtual public A {
    public:
      void print() override { cout << "C";}
  };

  class D : public B, public C {
    public:
      void print() override { cout << "D";}
  };
  ```
  In questo caso è necessario definire l'overriding di `print()`, altrimenti si otterrebbe un errore di compilazione:\
  _No unique final overrider for A::print()_
]

#slide(title: "Costruttore con classi virtuali")[
  + Vengono richiamati, una sola volta, i costruttori delle classi virtuali che si trovano nella gerarchia di derivazione di D. Se c'è più di una superclasse virtuale si procede nell'ordine di dichiarazione, _da sinistra verso destra e dall'alto verso il basso_
  + Vengono richiamati i costruttori delle superclassi dirette non virtuali, escludendo di richiamare eventuali costruttori di classi virtuali
  + Costruttore proprio
]

#slide(title: "Esempio")[
  #grid(
    columns: (50%, 50%),
    [
      ```cpp
      class V1 {
        public:
          V1(int x) { cout << "V1(" << x << ")\n"; }
      };

      class V2 {
        public:
          V2(int y) { cout << "V2(" << y << ")\n"; }
      };

      class V3 : public virtual V1 {
        public:
          V3() : V1(10) { cout << "V3\n"; }
      };
      ```
    ],
    [
      ```cpp
      class N1 {
        public:
          N1(int z) { cout << "N1(" << z << ")\n"; }
      };

      class N2 : public virtual V2, public N1 {
        public:
          N2() : V2(20), N1(30) { cout << "N2\n"; }
      };

      class N3 : public virtual V3, public virtual V2 {
        public:
          N3() : V1(50), V3(), V2(40) { cout << "N3\n"; }
      };
      ```
    ]
  )
  ```cpp
  class D : public N2, public virtual V1, public N3 {
    public:
      D() : V1(1), V2(2), V3(), N2(), N3() { cout << "D\n"; }
  };
  ```
]

#slide()[
  ```cpp
  int main(){
    D d;
  }
  ```
  Stampa:\
  V2(2)\
  V1(1)\
  V3\
  N1(30)\
  N2\
  N3\
  D\
]

#filled-slide[
  Gerarchia di tipi per l'I/O
]

#slide(title: "Gerarchia delle classi di I/O")[
  #text(size: 0.8em)[
    #align(center)[
      #diagram(
        node-stroke: 1pt,
        node-corner-radius: 4pt,
        node-inset: 8pt,
        spacing: (20pt, 38pt),

        // ios: riquadro tratteggiato
        node((2.5, 0), [`ios`], stroke: (thickness: 1pt, dash: "dashed")),

        node((0.5, 1), [`istream`]),
        node((4.5, 1), [`ostream`]),

        node((2.5, 2), [`iostream`]),

        node((0, 3), [`ifstream`]),
        node((1, 3), [`istringstream`]),
        node((2, 3), [`fstream`]),
        node((3, 3), [`stringstream`]),
        node((4, 3), [`ofstream`]),
        node((5, 3), [`ostringstream`]),

        // Ereditarietà virtuale (tratteggiata)
        edge((0.5, 1), (2.5, 0), "--|>"),
        edge((4.5, 1), (2.5, 0), "--|>"),

        // Ereditarietà normale
        edge((2.5, 2), (0.5, 1), "-|>"),
        edge((2.5, 2), (4.5, 1), "-|>"),

        edge((0, 3), (0.5, 1), "-|>"),
        edge((1, 3), (0.5, 1), "-|>"),
        edge((2, 3), (2.5, 2), "-|>"),
        edge((3, 3), (2.5, 2), "-|>"),
        edge((4, 3), (4.5, 1), "-|>"),
        edge((5, 3), (4.5, 1), "-|>"),
      )
    ]
  ]
]

#slide(title: "Classe ios")[
  ```cpp
  class ios {
    int state;
  public:
    enum io_state { goodbit = 0, eofbit = 1, failbit = 2, badbit = 4 };
    int good() const {
      return state == io_state::goodbit;
    }
    int eof() const;
    int fail() const;
    int bad() const;
    int rdstate() const;
    void clear(int i = 0);
  };
  ```
  Uno stream può trovarsi quindi in 8 ($2^3$) stati di funzionamento diversi.\
  Lo stato è un intero nell'intervallo \[0,7\] rappresentato con tre bit 
  $ "bad fail eof" $
]

#slide()[
  - _eof_ == 1 se e solo se si è verificato un "end-of-input" nello stream
  - _fail_ == 1 se e solo se una precedente operazione di I/O sullo stream è fallita, normalmente è possibile continuare. Ad esempio, ci si aspettava un `int` ed è arrivato un `char`
  - _bad_ == 1 se e solo se una precedente operazione di I/O sullo stream è fallita con perdita dei dati, normalmente non è possibile continuare

  Il metodo `clear(int x = 0)` porta lo stream di invocazione nello stato x.
]

#slide(title: "Classe istream")[
  Rappresenta lo stream di input.\
  `cin` è un oggetto di istream.\
  Include l'overloading dell'operatore di input `operator >>`
  ```cpp
  class istream: public virtual ios{
    public:
      istream& operator>>(char &);
      istream& operator>>(int &);
      istream& operator>>(double &);
      istream& operator>>(char*);       //array di char
  };
  ```
  Ignorano spaziature presenti *prima* del valore da prelevare.
]

#slide(title: "Overloading operator>>")[
  ```cpp
  class Instagram{
    friend istream& operator>>(istream&, Instagram&);
    private:
      int sec, quantita;
  };

  istream& operator>>(istream& is, Instagram& i) {
    is >> i.sec >> i.quantita;
    return is;
  }
  ```

]

#slide(title: "Gestione degli errori di input")[
  #grid(
    columns: (1.5fr, 1fr),
    gutter: 1em,
    ```cpp
    int main() {
      Instagram post;
      while (cin.good()) {
        cin >> post;
        if (cin.fail()) {
          cout << "Input non valido, ripetere!\n";
          cin.clear();           // azzera failbit
          char c = 0;
          while (c != 10) {
            cin.get(c);          // svuota cin
          }
          cin.clear();
        } else {
          cin.clear(ios::failbit); // forza l'uscita dal ciclo
        }
      }
    }
    ```,
    [
      #text(size: 0.8em)[
        - `cin.fail()` rileva una lettura non riuscita
        - `clear()` è necessario *prima* di `get()`: con `failbit` acceso le letture non fanno nulla
        - Si scarta il resto della riga fino al `\n` (codice 10)
        - Con input valido, `clear(ios::failbit)` imposta lo stato a `failbit`, quindi `cin.good()` diventa falso e il ciclo termina
      ]
    ],
  )
]

#slide(title: "Classe ostream")[
  ```cpp
  class ostream : public virtual ios {
    public:
      ostream& operator<<(char);
      ostream& operator<<(int);
      ostream& operator<<(double);
      ostream& operator<<(const char*);
      ostream& operator<<(const void*);
      ostream& flush();
  };
  ```
  Il buffer di `ostream` viene svuotato dal metodo `flush()`, tale metodo viene invocato automaticamente con `endl`, mentre il solo carattere di fine riga `\n` non svuota il buffer.
]

#slide(title: "I/O testuale e binario")[
  #text(size: 0.7em)[
    L'input da uno _istream_ in binario, cioè carattere per carattere, può essere fatto tramite i seguenti metodi.
    ```cpp
    class istream: public virtual ios{
      public:
        int get();
        istream& get(char& c);
        istream& get(char* p, int n, char c = '\n');
        istream& read(char* p, int n);
        istream& ignore(int n = 1, int e = EOF);
        int gcount() const;
    };
    ```
    - il metodo `get()` preleva un singolo carattere e lo restituisce convertito ad intero. Tentare di leggere EOF ritorna -1
    - il metodo `get(char* p, int n, char c = '\n')` preleva n-1 caratteri dall'oggetto _istream_ di invocazione oppure m < n-1 caratteri sino a che incontra il carattere di terminazione _c_.
    - il metodo `read(char* p, int n)` preleva dall'oggetto _istream_ di invocazione _n_ caratteri, a meno che non incontri prima EOF, e li memorizza in una stringa puntata da _p_.
    - il metodo `ignore(int n=1, int e = EOF)` effettua il prelievo di _n_ caratteri ma non li memorizza
    - il metodo `gcount()` ritorna il numero di caratteri effettivamente prelevati nell'ultima invocazione di `get(char*, int, char)`, `read()` o `ignore()`
  ]
]

#slide(title: "Stream di file e stringhe")[
  Si possono definire stream associati a file con:
  - ifstream
  - ofstream
  - fstream
  Si possono definire stream associati a stringhe con:
  - istringstream
  - ostringstream
  - stringstream
]