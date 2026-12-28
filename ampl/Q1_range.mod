#Q1 extra: How much can the tons of input a for grade b change without raising the cost?
#Load after Q1_xijk.mod, because it uses the same sets, parameters and x

#Lowest total cost, filled in by Q1_range.run after the first solve
param Best_Cost default Infinity;
#Input being tested
param a in I default 1;
#Grade being tested
param b in J default 1;

#Tons of input a used for grade b
minimize Pair_Tons: sum{k in P}x[a,b,k];
subject to
#Total cost stays at the lowest cost (used only once Best_Cost is known; 1e-6 allows for rounding)
Stay_Optimal{1..1: Best_Cost < Infinity}: sum{i in I}sum{j in J}sum{k in P}(CI[i]+CP[k])*x[i,j,k] <= Best_Cost + 1e-6;

#Smallest tons of input i for grade j, filled in by Q1_range.run
param Min_Tons{I,J};
#Largest tons of input i for grade j, filled in by Q1_range.run
param Max_Tons{I,J};
