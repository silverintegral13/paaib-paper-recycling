#Q1: Model developed in class, with variables w and z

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

var w{I,P} >= 0; #Tons of input i put through process k
var z{I,J} >= 0; #Tons of pulp from input i used for grade j

#Total cost of buying and processing the input
minimize Total_Cost: sum{i in I}sum{k in P}(CI[i]+CP[k])*w[i,k];
subject to
#Input put through process k cannot be more than its capacity
Process_Capacity{k in P}: sum{i in I}w[i,k] <= K[k];
#Each grade gets exactly the pulp it needs
Pulp_Requirement{j in J}: sum{i in I}z[i,j] = D[j];
#Pulp made from input i = pulp that input i gives to the grades
Pulp_Balance{i in I}: sum{k in P}PC[i]*E[k]*w[i,k] = sum{j in J}z[i,j];
#An input is not used for a grade it is not suitable for
Infeasible_Pairs{i in I, j in J: FC[i,j]=0}: z[i,j] = 0;

#Worked out after solving, only for the answer to Q1(b)(ii)
#Total pulp obtained from input i
param Pulp_From{i in I}:= sum{j in J}z[i,j].val;
#Tons of input i that went into grade j: the input is split over the grades in the same ratio as its pulp
param Input_Tons{i in I, j in J}:= if Pulp_From[i] > 0 then (sum{k in P}w[i,k].val)*z[i,j].val/Pulp_From[i] else 0;
