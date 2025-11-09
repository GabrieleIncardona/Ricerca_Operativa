# Dati
set T;                          # Insieme dei processi
param r;                        # Numero di processori
param p {T, 1..r};              # Tempo di esecuzione del processo i sul processore j
param d {T};                    # Orario di consegna previsto per ogni processo

# Variabili
var s{T, 1..r} >= 0;            # Inizio dell'operazione del processo i sul processore j
var C {T} >= 0;                 # Tempo di completamento del processo i
var L {T} >= 0;                 # Ritardo del processo i
var Lmax >= 0;                  # Massimo ritardo tra tutti i processi
var x {T, T,1..r} binary;


# Funzione obiettivo
minimize Max_Lateness: Lmax;

# Vincoli
# Definizione del vincolo di Sequenzialità delle operazioni sui processori
subject to Sequenza_Processori {i in T, j in 1..r-1}:
    s[i, j+1] >= s[i, j] + p[i, j];

# Definizione del vincolo di Sequenzialità dei processi sullo stesso processore
param M := 1000;
subject to Sequenza_Processi_1 {j in 1..r, i in T, k in T: i != k}:
    s[k, j] >= s[i, j] + p[i, j] - M * (1 - x[i, k, j]);

subject to Sequenza_Processi_2 {j in 1..r, i in T, k in T: i != k}:
    s[i, j] >= s[k, j] + p[k, j] - M * x[i, k, j];

# in questo modo non possono essere entrambe vere o entrambe false contemporaneamente
subject to Sequenza_Validazione {j in 1..r, i in T, k in T: i != k}:
    x[i, k, j] + x[k, i, j] = 1;


# Calcolo del tempo di completamento del processo i-esimo
subject to Tempo_Completamento {i in T}:
    C[i] = s[i, r] + p[i, r];

# Calcolo del ritardo
subject to Ritardo {i in T}:
    L[i] >= C[i] - d[i];

# massimo ritardo
subject to Max_Ritardo {i in T}:
    Lmax >= L[i];
