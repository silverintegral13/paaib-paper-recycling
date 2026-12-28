#Q1: Reformulated model, with only the variable x[i,j,k]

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

var x{I,J,P} >= 0; #Tons of input i used to produce pulp for grade j using process k

#Total cost of buying and processing the input
minimize Total_Cost: sum{i in I}sum{j in J}sum{k in P}(CI[i]+CP[k])*x[i,j,k];
subject to
#Input put through process k cannot be more than its capacity
Process_Capacity{k in P}: sum{i in I}sum{j in J}x[i,j,k] <= K[k];
#Each grade gets exactly the pulp it needs
Pulp_Requirement{j in J}: sum{i in I}sum{k in P}PC[i]*E[k]*x[i,j,k] = D[j];
#An input is not used for a grade it is not suitable for
Infeasible_Pairs{i in I, j in J, k in P: FC[i,j]=0}: x[i,j,k] = 0;
