# Q1, reformulated model: only x[i,j,k] is used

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

# tons of input i used to produce pulp for grade j using process k
var x{I,J,P} >= 0;

minimize Total_Cost:
    sum{i in I, j in J, k in P} (CI[i] + CP[k]) * x[i,j,k];

subject to Process_Capacity{k in P}:
    sum{i in I, j in J} x[i,j,k] <= K[k];

subject to Pulp_Requirement{j in J}:
    sum{i in I, k in P} PC[i] * E[k] * x[i,j,k] = D[j];

subject to Infeasible_Pairs{i in I, j in J, k in P: FC[i,j] = 0}:
    x[i,j,k] = 0;
