#Q1 extra: Same as Q1_xijk.mod, but x is defined only for the feasible combinations
#So the constraint that sets x to 0 is not needed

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

#Feasible combinations of input, grade and process
set ARCS:= {i in I, j in J, k in P: FC[i,j]=1};

var x{ARCS} >= 0; #Tons of input i used to produce pulp for grade j using process k

#Total cost of buying and processing the input
minimize Total_Cost: sum{(i,j,k) in ARCS}(CI[i]+CP[k])*x[i,j,k];
subject to
#Input put through process k cannot be more than its capacity
Process_Capacity{k in P}: sum{(i,j,k) in ARCS}x[i,j,k] <= K[k];
#Each grade gets exactly the pulp it needs
Pulp_Requirement{j in J}: sum{(i,j,k) in ARCS}PC[i]*E[k]*x[i,j,k] = D[j];
