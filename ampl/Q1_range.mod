# Q1 extra: how far can each input-grade tonnage move without raising the cost?
# Load after Q1_xijk.mod.
param Best_Cost default Infinity;   # optimal cost, filled in by the run file
param a in I default 1;             # input being tested
param b in J default 1;             # grade being tested

minimize Pair_Tons: sum{k in P} x[a,b,k];

subject to Stay_Optimal{1..1: Best_Cost < Infinity}:
    sum{i in I, j in J, k in P} (CI[i] + CP[k]) * x[i,j,k] <= Best_Cost + 1e-6;

param Min_Tons{I,J};
param Max_Tons{I,J};
