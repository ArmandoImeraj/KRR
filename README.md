# Knowledge Representation and Reasoning

![Prolog](https://img.shields.io/badge/Prolog-SWI--Prolog-E61B23)
![ASP](https://img.shields.io/badge/ASP-clingo-2C6FBB)

My assignments for the **Knowledge Representation and Reasoning** course of the Inter-Institutional Master's Programme in Artificial Intelligence.

Each assignment lives in its own folder, together with instructions for running it.

## Assignments

| # | Assignment | Technologies | Folder |
|:-:|---|---|---|
| 1 | Logic Programming and Answer Set Programming | Prolog, ASP | [assignment-1](assignment-1/) |

## Assignment 1

| Problem | Description | File |
|---|---|---|
| **1. Propositional logic** | Formula evaluation, finding models and countermodels, checking logical entailment | [logic.pl](assignment-1/logic.pl) |
| **2. Search** | Planning for a robot that transports samples under constraints, using depth-first search | [robot.pl](assignment-1/robot.pl) |
| **3. Fault diagnosis** | Finding all possible diagnoses, and those with minimum cost | [diagnosis.lp](assignment-1/diagnosis.lp) |

How to run: [assignment-1/README.md](assignment-1/README.md)

## Tools

- [SWI-Prolog](https://www.swi-prolog.org/) for the `.pl` files
- [clingo](https://potassco.org/clingo/) for the `.lp` files (`pip install clingo`, run with `python -m clingo`)

## Structure

```text
KRR/
├── README.md
└── assignment-1/
    ├── README.md
    ├── logic.pl
    ├── robot.pl
    ├── diagnosis.lp
    └── instances/
        ├── diag1.lp
        └── diag2.lp
```
