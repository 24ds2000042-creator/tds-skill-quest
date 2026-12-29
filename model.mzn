% MERIDIAN LOGISTICS -- NIGHT SHIFT ASSIGNMENT BRIEF
% Instance token: FG-98763F2FB7
% Reconciled model: Section G waives Section F (J11 is cleared for M3).

include "globals.mzn";

enum JOB = {J1, J2, J3, J4, J5, J6, J7, J8, J9, J10, J11, J12, J13, J14, J15, J16, J17, J18};
enum LINE = {M1, M2, M3, M4, M5, M6};

array[JOB] of var LINE: assign;

% Cost matrix (cost[job, line])
array[JOB, LINE] of int: cost = [|
  12,  7,  1, 10, 12, 10 | % J1
   9,  9, 10, 13, 11,  3 | % J2
   7,  7,  9,  9,  3, 13 | % J3
   8,  7, 11,  3,  8, 11 | % J4
  11, 13, 13,  3,  8, 11 | % J5
   2, 11, 11,  8, 12, 11 | % J6
   7,  8, 12,  3, 12, 10 | % J7
   8,  7,  1, 13, 11, 13 | % J8
   3, 11, 12, 11, 10, 11 | % J9
   8,  7,  1,  9,  2,  7 | % J10
   8,  8,  1, 12,  7, 12 | % J11
   8, 12,  1, 10,  8, 13 | % J12
   8,  1,  8,  9,  7,  7 | % J13
   1, 11,  9, 10,  8,  7 | % J14
  13,  7,  7, 11, 12,  3 | % J15
  11,  3,  8, 12, 12, 11 | % J16
   7, 13,  7, 11,  1, 13 | % J17
  13,  1, 10,  8,  8,  7 | % J18
|];

% SECTION A: Line capacity (at most 4 jobs per line)
constraint forall(m in LINE)(count(assign, m) <= 4);

% SECTION E2: Audit staffing (M1 must run EXACTLY 3 jobs)
constraint count(assign, M1) == 3;

% SECTION B + SECTION G: Clearances (J11 remains cleared for M3)
constraint assign[J1]  in {M2, M3, M5};
constraint assign[J2]  in {M1, M4, M6};
constraint assign[J3]  in {M1, M2, M5, M6};
constraint assign[J4]  in {M3, M4};
constraint assign[J5]  in {M4, M5};
constraint assign[J6]  in {M1, M2, M4, M5};
constraint assign[J7]  in {M1, M2, M4};
constraint assign[J8]  in {M2, M3};
constraint assign[J9]  in {M1, M4, M5};
constraint assign[J10] in {M3, M5};
constraint assign[J11] in {M1, M3, M6};
constraint assign[J12] in {M1, M2, M3};
constraint assign[J13] in {M2, M3, M6};
constraint assign[J14] in {M1, M2, M4};
constraint assign[J15] in {M3, M6};
constraint assign[J16] in {M1, M2, M5, M6};
constraint assign[J17] in {M1, M3, M5, M6};
constraint assign[J18] in {M2, M6};

% SECTION C: Separations
constraint assign[J10] != assign[J12];
constraint assign[J10] != assign[J8];
constraint assign[J10] != assign[J18];
constraint assign[J5]  != assign[J6];
constraint assign[J1]  != assign[J13];

% SECTION D: Tier precedence (strictly lower tier number)
constraint assign[J9]  < assign[J8];
constraint assign[J11] < assign[J2];
constraint assign[J1]  < assign[J17];
constraint assign[J11] < assign[J10];

var int: total_cost = sum(j in JOB)(cost[j, assign[j]]);
constraint total_cost <= 36;

solve minimize total_cost;

output ["objective = \(total_cost)\n"] ++ ["\(j) -> \(assign[j])\n" | j in JOB];
