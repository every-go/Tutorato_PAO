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
  title: "Tutorato 8",
  date: "11 dicembre 2026",
)

#filled-slide()[
  Eccezioni
]

#slide(title: "Sintassi")[
  Si usano due blocchi:
  - try { *Pezzo di programma che può causare l'eccezione* }
  - catch (*Possibile eccezione*) {*Come gestire l'eccezione*}
  Per lanciare l'eccezione si usa throw, che può sollevare espressioni di *qualsiasi tipo*.
]

#slide(title: "Come funziona")[
  La funzione in cui si verifica la situazione eccezionale lancia un'eccezione tramite throw.
  ```cp
  class Problema{};

  void ThrowIfEmpty(const vector<int>& v){
    if(v.empty()){
      throw Problema();
    }
  }
  ```
  Nella funzione chiamante:
  ```cp
  try { ThrowIfEmpty(v); }
  catch(const Problema& p){
    cerr << "Problema, il vettore è vuoto!";
  }
  ```
]

#slide(title: "Flusso del controllo da throw")[
  Se l'espressione *throw* è collocata in un blocco *try* nel corpo della stessa funzione F, l'esecuzione abbandona il blocco *try* e vengono esaminate in successione tutte le *catch* associate a tale blocco
  ```cpp
  void F(){
    try {
      cout << "prima ";
      throw 42;                  // si abbandona subito il try
      cout << "mai stampato";    // non viene eseguita
    }
    catch(string s) { cout << "string"; }       // tipo diverso: saltata
    catch(int i)    { cout << "int: " << i; }   // type match
  }
  // stampa: prima int: 42
  ```
]

#slide()[
  Se si trova un type match per una *catch*, l'eccezione viene catturata e viene eseguito il codice della *catch*. Al termine del suo corpo il controllo dell'esecuzione passa al punto di programma che segue l'ultimo blocco *catch*
  ```cpp
  void F(){
    try { throw 42; }
    catch(int i)    { cout << "catturata " << i << "\n"; }
    catch(double d) { cout << "mai raggiunta\n"; }   // solo la prima catch che fa match viene eseguita
    cout << "qui si prosegue\n";                     // punto che segue l'ultimo blocco catch
  }
  // stampa: catturata 42
  //         qui si prosegue
  ```
]

#slide()[
  Se non si trova un type match per una *catch* oppure se l'istruzione *throw* non era collocata all'interno di un blocco *try* della stessa funzione F, la ricerca continua nella funzione che ha invocato la funzione F
  ```cpp
  void G(){ throw Problema(); }        // nessun try in G

  void F(){
    try { G(); }
    catch(int i) { cerr << "int"; }    // nessun match: si risale a chi ha chiamato F
  }

  int main(){
    try { F(); }
    catch(const Problema& p) { cerr << "Riccardo ha rubato il formaggio"; }   // match trovato qui
  }
  ```
]

#slide()[
  Questa ricerca bottom-up sullo stack delle chiamate di funzione continua fino a quando non si trova una *catch* che cattura l'eccezione o si arriva alla funzione main, che richiama la funzione di libreria *terminate()* che di default chiama *abort()* che fa terminare il programma in errore
  ```cpp
  void G(){ throw Problema(); }
  void F(){ G(); }                 // nessuna catch

  int main(){
    F();                           // nessuna catch nemmeno qui
  }
  // l'eccezione esce da main: terminate() -> abort(), programma terminato in errore
  ```
]

#slide(title: "Rilanciare un'eccezione")[
  È possibile che una clausola *catch* non possa gestire direttamente l'eccezione, in tal caso essa rilancia l'eccezione alla funzione chiamante con una throw.
  ```cp
  catch(const Problema& p){
    cerr << "Errore fine file";
    throw;
  }
  ```
]

#slide()[
  Esempio: la funzione che carica i dati registra l'errore, ma solo il chiamante sa cosa fare.
  ```cpp
  void caricaDati(ifstream& in){
    try { leggiRecord(in); }          // lancia FineFile se il file è troncato
    catch(const FineFile& e){
      cerr << "Errore fine file";     // qui so solo registrare l'errore
      throw;                          // il chiamante decide come rimediare
    }
  }

  int main(){
    try { caricaDati(in); }
    catch(const FineFile& e){
      // avvisa l'utente e chiede un altro file
    }
  }
  ```
]

#slide(title: "Clausola catch generica")[
  ```cp
  try{
    rs.use();
    ... // codice che può sollevare eccezioni
    rs.release();
  }
  catch(...){
    rs.release(); //esegue il codice che non sarebbe stato eseguito in caso di eccezione
    throw; //rilancio l'eccezione al chiamante
  }
  ```
]

#slide(title: "Match del tipo delle eccezioni")[
  La *catch* che cattura un'eccezione di tipo *E* è la prima catch incontrata durante la ricerca che abbia un _tipo T compatibile con E_.\
  Le regole che definiscono la compatibilità sono le seguenti:
  - Il tipo T è uguale al tipo E
  - Il tipo E è un sottotipo di T, ovvero:
    - E è un sottotipo derivato pubblicamente da T
    - T è un tipo puntatore B\* ed E è un tipo puntatore D\* dove D è un sottotipo di B
    - T è un tipo riferimento B& ed E è un tipo di riferimento D& dove D è sottotipo di B
  - T è il tipo void\* ed *E* è un qualsiasi tipo puntatore

  *NON* possono essere applicate altre conversioni implicite (ad esempio da `int` a `double`)
]

#slide(title: "Nota bene")[
  Considerando la gerarchia D che deriva da B, si sa che D è anche un B.\
  Pertanto, se si vogliono differenziare le eccezioni, le catch vanno ordinate dal tipo più specifico al più generale:
  ```cpp
  catch(D* d){

  }
  catch(B* b){

  }
  ```
  Se `catch(B*)` venisse prima, catturerebbe anche i `D*` e la `catch(D*)` non sarebbe mai raggiunta.
]

#filled-slide()[
  Shortcut per il codice
]

#slide(title: "auto e decltype")[
  #grid(
    columns: (50%, 50%),
    [
      *auto*\
      Keyword per dichiarare variabili senza specifica del loro tipo.\
      ```cpp
      void fun(const vector<int>& v){
        auto ci = v.begin();
        ....
      }

      auto DeduceReturnType();
      ```
    ],
    [
      *decltype*\
      Determina staticamente il tipo di espressioni
      ```cpp
      int x = 3;
      decltype(x) y = 4; //y avrà lo stesso tipo di x, ovvero int
      ```
    ]
  )
]

#slide(title: "Inizializzazione array e contenitori")[
  ```cp
  int* a = new int[3] {1, 2, 0};

  vector<string> vs = {"first", "second", "third"};
  ```
]

#slide(title: "default e delete")[
  #grid(
    columns: (50%, 50%),
    [
      *default*\
      Costruttore di default, copia, assegnazione e distruttore si possono rendere di default
      ```cpp
      class A{
        public:
          A(int x) {}
          A() = default;
          virtual ~A() = default;
      };
      ```
    ],
    [
      *delete*\
      Permette di rendere non disponibile uno dei componenti del precedente elenco (o una specifica overload)
      ```cpp
      class NoCopy{
        public:
          NoCopy() = default;
          NoCopy(const NoCopy&) = delete;
          NoCopy& operator=(const NoCopy&) = delete;
      };
      class OnlyDouble{
        public:
          static void f(double){}
          template<class T>
          static void f(T) = delete;
      };
      ```
    ]
  )
]

#slide(title: "override, final, nullptr")[
  *override* per dichiarare esplicitamente quando si definisce l'overriding di un metodo virtuale.\
  *final* proibisce alle classi derivate di effettuare overriding.\
  *nullptr* sostituisce la macro NULL ed il valore 0, convertibile implicitamente a qualsiasi tipo puntatore ed a bool.
]

#slide(title: "Chiamate di costruttori")[
  Un costruttore nella sua lista di inizializzazione può invocare un altro costruttore della stessa classe (costruttore delegante).\
  Diverso dal chiamare il costruttore della superclasse.\
  ```cpp
  class C{
    private:
      int x, y;
    public:
      C(int a, int b) : x(a), y(b) {}
      C(): C(0,0) {}
  };
  ```
]

#slide(title: "Range based for loop")[
  In sostituzione del classico `for(int i=0; i<5; ++i)` si può usare:
  ```cp
  for(int& i : v){}
  for(auto i : v){}
  for(int n : {0, 1, 2}){}
  ```
]

#slide(title: "C++17")[
  #grid(
    columns: (40%, 60%),
    [
      *Nested namespaces*
      ```cp
      namespace Game{
        namespace Graphics{
          ....
        }
      }
      ```
    ],
    [
      *Variable declaration in condition*
      ```cp
      if(auto it = find(v.begin(), v.end(), x);
         it != v.end()){
        *it = x+1;
      }
      ```
    ]
  )
]

#slide(title: "C++20: 3-way comparison operator")[
  Prima di C++20 servivano fino a 6 operatori (`<`, `<=`, `>`, `>=`, `==`, `!=`). Ora ne basta uno: `<=>` (header `<compare>`) confronta due valori e restituisce un oggetto che dice _come_ si relazionano.
  ```cp
  (x <=> y) < 0   // true se x < y
  (x <=> y) > 0   // true se x > y
  (x <=> y) == 0  // true se x e y sono equivalenti
  ```
  #text(size: 19pt)[
    - Il risultato è un tipo _ordering_ (`strong_ordering`, `weak_ordering`, `partial_ordering`) confrontabile con `0`
    - Il compilatore riscrive `a < b` come `(a <=> b) < 0`, e lo stesso per `<=`, `>`, `>=`
    - Con `= default` il confronto è generato membro per membro, in ordine lessicografico (insieme a `==` e `!=`):
  ]
  ```cp
  struct Point {
    int x, y;
    auto operator<=>(const Point&) const = default;
  };
  ```
]

#filled-slide()[
  Funtori
]

#slide(title: "Cos'è")[
  #text(size: 20pt)[
    Un funtore è un oggetto di una classe che può essere trattato come fosse una funzione (o un puntatore a funzione).\
    Si fa l'overloading dell'operator(), che può avere qualsiasi numero di parametri di qualsiasi tipo e ritornare qualsiasi tipo.\
    Chiamare l'oggetto con la sintassi `f(args)` invoca quindi il suo operator()
  ]
  ```cpp
  class MoltiplicaPer{
    private:
      int factor;
    public:
      MoltiplicaPer(int x): factor(x) {}
      int operator() (int y) const {
        return factor*y;
      }
  };

  int main(){
    vector<int> v = {1, 2, 3};
    transform(v.begin(), v.end(), v.begin(), MoltiplicaPer(2));
    //moltiplica ogni elemento in [first, last) e scrive il risultato nel contenitore a partire da result
  }
  //transform(InputIterator first, InputIterator last, OutputIterator result, UnaryOperation op)
  ```
]

#slide(title: "Altro esempio")[
  ```cpp
  class Functor{
    private:
      int fattore;
    public:
      Functor(int m=1): fattore(m) {}
      void operator() (int x) const {
        cout << fattore * x << " ";
      }
  };

  void fun1(const vector<int>& v){
    Functor f(2);
    for_each(v.begin(), v.end(), f);
  }
  ```
  `for_each` accetta qualunque _oggetto invocabile_ (puntatore a funzione, funtore, lambda) e per ogni elemento `x` di `v` esegue `f(x)`, cioè `Functor::operator()`.
]

#slide(title: "Espressioni lambda")[
  `[capture list] (lista parametri) -> return-type { corpo }`\ \
  Lista parametri e return-type sono opzionali\

  `[capture list]` elenca la lista delle variabili della closure, cioè variabili all'esterno della lambda espressione usate come l-valore o r-valore. Casi speciali:
  - `[&]` = tutte per riferimento
  - `[=]` = tutte per valore
  - `[&, x]` = tutte per riferimento tranne x per valore
  - `this` solo per valore
]

#slide(title: "Esempi")[
  Derivati dal mio progetto della biblioteca in Qt.\
  + ```cpp
  QList<Biblioteca*> oggetti = manager->loadBibliotecaListFromJson(filePath);
  sort(oggetti.begin(), oggetti.end(), [](Biblioteca* a, Biblioteca* b){
      return a->getTitolo() < b->getTitolo();
  });
  ```
  + ```cpp
  connect(selezione, &QComboBox::currentTextChanged, this, [this](const QString& text){
      if(text == "Seleziona un'opzione")
          clearLayout(modifyLayout);
      if(text == "Riviste")
          menuRiviste();
      if(text == "Manga")
          menuManga();
      if(text == "Libri")
          menuLibri();
      if(text == "Cd")
          menuCd();
      if(text == "Film")
          menuFilm();
  });
  ```
]
