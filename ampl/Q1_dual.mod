#Q1 extra: Dual of the model in Q1_xijk.mod

#Number of input materials
param NI;
#Number of processes
param NP;
#Number of paper grades
param NG;

#Input materials (index i)
set I:= 1..NI;
#Paper grades (index j)
set J:= 1..NG;
#Processes (index k)
set P:= 1..NP;

#Pulp content of input i (tons of pulp in one ton of input)
param PC{I};
#Cost of one ton of input i
param CI{I};
#Efficiency of process k
param E{P};
#Capacity of process k (tons of input)
param K{P};
#Cost of putting one ton of input through process k
param CP{P};
#Pulp needed for grade j (tons)
param D{J};
#Feasible combinations: 1 if input i can be used for grade j, 0 if not
param FC{I,J};

var u{J}; #Value of one ton of pulp for grade j
var v{P} >= 0; #Value of one ton of capacity on process k

#Value of the pulp needed minus value of the capacity
maximize Dual_Value: sum{j in J}D[j]*u[j] - sum{k in P}K[k]*v[k];
subject to
#For every feasible combination, the value from one ton of input cannot be more than its cost
Dual_Limit{i in I, j in J, k in P: FC[i,j]=1}: PC[i]*E[k]*u[j] - v[k] <= CI[i]+CP[k];
