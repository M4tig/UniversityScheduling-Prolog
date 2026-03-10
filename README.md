# University Scheduling and Event Analysis in Prolog

Prolog project for querying, organizing, and analyzing academic scheduling data, including events without assigned rooms, course workloads, room occupancy, and seating arrangements under positional constraints.

---

## Project Description

This project was developed for the **Logic Programming** course and works over a structured academic dataset containing:

- **events**
- **timetables**
- **courses**
- **class groups**
- **rooms by category**

Using Prolog predicates, the system supports several kinds of reasoning and queries over that data, including:

- detecting events without assigned rooms
- filtering events by weekday or academic period
- organizing events by semester and period
- searching disciplines associated with a course
- computing course workload evolution
- analyzing room occupancy
- detecting critical occupancy cases
- validating seating constraints around a table

The implementation is based on three main files:
- `dados.pl` — academic scheduling dataset
- `keywords.pl` — room and course metadata
- `projetoLP.pl` — query predicates and logic rules

---

## Main Features

### Data Quality Queries
- List all events without an assigned room
- Filter roomless events by weekday
- Filter roomless events by academic period or semester

### Event and Discipline Queries
- Organize event IDs by academic period
- Find events with duration below a given threshold
- Search disciplines associated with a course
- Organize disciplines by semester

### Workload Analysis
- Compute the number of hours of a course in a given period
- Analyze the evolution of course workload across different periods

### Room Occupancy Analysis
- Compute occupied hours for a room type in a given time slot
- Calculate maximum possible occupation
- Compute occupancy percentages
- Detect critical occupancy cases

### Seating Arrangement Reasoning
- Represent table seating positions
- Apply positional constraints such as:
  - head of the table
  - side positions
  - opposite / non-adjacent style restrictions
  - front / not in front
- Validate whether a seating arrangement satisfies all restrictions

---

## Project Structure

```text
.
├── README.md
├── dados.pl        # Academic event and timetable dataset
├── keywords.pl     # Room categories and course metadata
└── projetoLP.pl    # Main Prolog predicates and rules

---

## Core Predicates

Some of the main predicates implemented in this project include:

- `eventosSemSalas/1`
- `eventosSemSalasDiaSemana/2`
- `eventosSemSalasPeriodo/2`
- `organizaEventos/3`
- `eventosMenoresQue/2`
- `procuraDisciplinas/2`
- `organizaDisciplinas/3`
- `horasCurso/4`
- `evolucaoHorasCurso/2`
- `numHorasOcupadas/6`
- `ocupacaoMax/4`
- `percentagem/3`
- `ocupacaoCritica/4`
- `casosCriticos/2`
- `ocupacaoMesa/3`

These predicates cover both scheduling analysis and logic-based constraint solving.

---

## Example Query Areas

Here are some examples of the kinds of questions the system can answer:

- Which events have no assigned room?
- Which roomless events occur on a specific weekday?
- Which events take place in a given academic period?
- Which disciplines belong to a specific course?
- How many hours does a course have in a given semester?
- Which room categories are close to critical occupancy levels?
- Is a given seating arrangement valid under a set of constraints?

---

## Technical Highlights

- Developed in **Prolog**
- Logic-based querying over structured academic data
- Use of recursion, filtering, and list processing
- Constraint validation through declarative rules
- Combination of timetable analysis and symbolic reasoning
- Clear separation between:
  - raw data
  - metadata
  - query logic

---

## Running the Project

You can load the project in a Prolog interpreter such as **SWI-Prolog**.

### Start SWI-Prolog

```bash
swipl
['projetoLP.pl'].
```

Because `projetoLP.pl` already imports `dados.pl` and `keywords.pl`, loading the main file should be enough.

You can then run queries such as:

```prolog
eventosSemSalas(Eventos).
organizaEventos([1,2,3,4,5], p1, EventosNoPeriodo).
eventosMenoresQue(2.0, Eventos).
procuraDisciplinas(leic-t, Disciplinas).
casosCriticos(Threshold, Casos).
```

## Notes

* The project is written in Portuguese, including predicate names and comments.
* The dataset is static and included directly in the repository.
* The focus of the project is on logical correctness and query design rather than user interface.
* Since this was an academic project, the repository is intentionally lightweight and centered on the Prolog source files.

## Credits

This project was developed as part of the Logic Programming course by:

- [Martim Afonso](https://github.com/M4tig)