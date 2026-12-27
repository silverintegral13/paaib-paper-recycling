# Paper Recycling dashboard

PAAIB Assignment 1, Question 1, Group 5.

- **Dashboard:** https://silverintegral13.github.io/paaib-paper-recycling/
- **AMPL notebook:** [open in Google Colab](https://colab.research.google.com/github/silverintegral13/paaib-paper-recycling/blob/main/Q1_Paper_Recycling.ipynb)

The dashboard opens with the class data. Every value can be changed, and "Back to class data" puts them all back. Without the notebook it shows saved AMPL runs.

To solve any other values, open the notebook and press Runtime, then Run all. The dashboard opens inside the notebook, and AMPL solves every change made there. It works with the free AMPL licence on Colab and the HiGHS solver.

| File | What it is |
|---|---|
| index.html | The dashboard |
| data.json | Class data, read by the notebook |
| saved_runs.json | Saved AMPL runs shown on the dashboard |
| Q1_Paper_Recycling.ipynb | Google Colab notebook |
| ampl | AMPL models, data, run files, outputs and Python code |
