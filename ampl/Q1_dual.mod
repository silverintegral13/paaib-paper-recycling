# Q1 extra, dual of the x[i,j,k] model

param NI integer > 0;               # number of input materials
param NP integer > 0;               # number of processes
param NG integer > 0;               # number of paper grades

set I := 1..NI;                     # input materials (i)
set J := 1..NG;                     # paper grades    (j)
set P := 1..NP;                     # processes       (k)

param PC{I} >= 0;                   # pulp content of input i
param CI{I} >= 0;                   # cost per ton of input i
param E{P}  >= 0;                   # efficiency of process k
param K{P}  >= 0;                   # capacity of process k (tons of input)
param CP{P} >= 0;                   # cost per ton of input on process k
param D{J}  >= 0;                   # pulp needed for grade j (tons)
param FC{I,J} binary;               # 1 if input i can be used for grade j

var u{J};                           # value of one ton of pulp for grade j
var v{P} >= 0;                      # value of one ton of capacity on process k

maximize Dual_Value:
    sum{j in J} D[j] * u[j] - sum{k in P} K[k] * v[k];

subject to Dual_Limit{i in I, j in J, k in P: FC[i,j] = 1}:
    PC[i] * E[k] * u[j] - v[k] <= CI[i] + CP[k];
