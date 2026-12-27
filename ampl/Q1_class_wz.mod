# Q1, model developed in class: variables w and z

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

var w{I,P} >= 0;                    # tons of input i put through process k
var z{I,J} >= 0;                    # tons of pulp from input i used for grade j

minimize Total_Cost:
    sum{i in I, k in P} (CI[i] + CP[k]) * w[i,k];

subject to Process_Capacity{k in P}:
    sum{i in I} w[i,k] <= K[k];

subject to Pulp_Requirement{j in J}:
    sum{i in I} z[i,j] = D[j];

subject to Pulp_Balance{i in I}:
    sum{k in P} PC[i] * E[k] * w[i,k] = sum{j in J} z[i,j];

subject to Infeasible_Pairs{i in I, j in J: FC[i,j] = 0}:
    z[i,j] = 0;

# Tons of input i that went into grade j. The input of each i is split over
# the grades in the same ratio as its pulp z[i,j].
param Pulp_From{i in I} := sum{j in J} z[i,j].val;
param Input_Tons{i in I, j in J} :=
    if Pulp_From[i] > 0
    then (sum{k in P} w[i,k].val) * z[i,j].val / Pulp_From[i] else 0;
