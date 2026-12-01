# Gradebook

A grade-keeping prototype built with Ruby on Rails 8 for the course CS403 Engineering Advanced Web Applications (2026/2027).

An instructor keeps track of courses, assessment items, students and grades; students log in to see their grades and the computed overall grade of each course.

- **Live application:** https://gradebook-pkby.onrender.com
- **Project report** (discussion, ER diagram, documentation): [docs/REPORT.md](docs/REPORT.md)

## Features

- **Public welcome page:** the courses of the last five semesters with the number of enrolled students. It has a semester filter that runs in the browser, and a statistics popup (count, min, max, mean, standard deviation) loaded with AJAX.
- **Instructor:**
  - edit personal info;
  - create, edit and delete students and courses;
  - define the assessment items of each course with their weights;
  - manage each class roster;
  - enter grades.
- **Student:** sees every course he/she is registered in, with the overall grade, and the detailed grades of each course (read only).
- **JSON API:** student transcript, submitting grades, and create/read/update/delete for students.

## Trying it out

All demo accounts use the password **`Password1`**.

| Role | Email |
|---|---|
| Instructor | `arben.dervishi@gradebook.edu` |
| Instructor | `elira.shehu@gradebook.edu` |
| Student | `ana.hoxha@students.gradebook.edu` (her CS201, Spr 2025 grades are 80, 70 and 90, which give an overall grade of 80.5) |
| Other students | `besnik.kola`, `dea.leka`, `erion.basha`, `fjona.gjoka`, `gentian.marku`, `hana.prifti`, `ilir.doko`, `jona.cela`, `klaudio.vata`, `lea.duka`, `mario.lika` (all `@students.gradebook.edu`) |

On the free hosting plan the application goes to sleep when nobody uses it, so the first page can take up to a minute to load.

## Technology

| | |
|---|---|
| Framework | Ruby on Rails 8.0 (Ruby 3.2 or newer) |
| Views | HAML templates, Bootstrap 5 |
| JavaScript | jQuery scripts in `app/javascript/`, loaded with importmap |
| Database | SQLite in development, PostgreSQL in production |
| Passwords | `has_secure_password` (bcrypt) |
| Hosting | Render |

## Running locally

Requirements: Ruby 3.2 or newer with Bundler. On Windows, use [RubyInstaller](https://rubyinstaller.org/) **with Devkit**, because `bcrypt` is compiled during installation.

```bash
git clone https://github.com/ErgysMonce/gradebook.git
cd gradebook
bundle config set --local without production   # PostgreSQL is only needed in production
bundle install
bin/rails db:migrate db:seed
bin/rails server
```

Then open http://localhost:3000. The seed data contains 2 instructors, 12 students, 13 courses over 7 semesters and about 380 grades. To start again from a clean database, run `bin/rails db:reset`.

## API

All API requests use JSON and HTTP Basic authentication with a user's email and password. The full documentation is in the [report](docs/REPORT.md#4-api-documentation).

```bash
BASE=http://localhost:3000
AUTH="arben.dervishi@gradebook.edu:Password1"

# Transcript of a student, grouped per semester (the semester range is optional)
curl -u $AUTH "$BASE/students/3/transcript?start_semester=Fall%202024&end_semester=Spr%202026"

# Submit grades
curl -u $AUTH -H "Content-Type: application/json" -X POST $BASE/grade_submissions \
     -d '{"grades":[{"student_id":3,"course_code":"CS201","semester":"Spr 2025","assessment_title":"Project","grade":88}]}'

# Students: list and create
curl -u $AUTH $BASE/students.json
curl -u $AUTH -H "Content-Type: application/json" -X POST $BASE/students.json \
     -d '{"student":{"name":"Nora","surname":"Zeka","email":"nora.zeka@students.gradebook.edu","password":"Password1"}}'
```

## Deployment

The application is deployed on [Render](https://render.com) using the Blueprint in `render.yaml`, which creates:
- a PostgreSQL database;
- a web service whose build script (`bin/render-build.sh`) installs the gems, compiles the assets, runs the migrations and loads the seed data.

`DATABASE_URL` and `SECRET_KEY_BASE` are provided by Render, so no credentials file is needed. The seed data is only loaded into an empty database.

To deploy a copy, fork this repository and create a new Blueprint from it in the Render dashboard (**New → Blueprint**).
