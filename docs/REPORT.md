# Gradebook: Project Report

CS403 Engineering Advanced Web Applications, coursework 2026/2027

Student: _Ergys Monce_

Live application: https://gradebook-pkby.onrender.com

1. [Project discussion](#1-project-discussion)
2. [Database ER diagram](#2-database-er-diagram)
3. [Project documentation](#3-project-documentation)
4. [API documentation](#4-api-documentation)
5. [Deployment](#5-deployment)

---

## 1. Project discussion

### 1.1 Overview

Gradebook is a prototype grade-keeping system for a university instructor. The instructor defines courses, the assessment items of each course, the students and their grades. Students log in to see their grades and the overall grade the system computes for each course. Visitors who are not logged in can see the courses offered in the last five semesters, with the number of students enrolled in each.

The specification says that, if the prototype is successful, the university may want to extend it into a replacement for its registry system. I kept this in mind throughout: the code follows the standard Rails conventions, and the data model can take new kinds of users and new features without being redesigned.

### 1.2 Architecture

The application is built with Ruby on Rails 8 and follows the Model–View–Controller pattern:

- the **models** (`app/models`) hold the validations and the calculations (overall grade, statistics, transcript);
- the **controllers** (`app/controllers`) load the records, check who is logged in using `before_action` filters, and decide what to render;
- the **views** (`app/views`) are HAML templates styled with Bootstrap.

Each concept of the system is a RESTful resource. Where one resource belongs to another, I used nested routes, so the URL itself shows the relationship:

```
/courses/:course_id/enrollments                          class roster of a course
/courses/:course_id/enrollments/:enrollment_id/grades    grades of one student in that course
```

### 1.3 Design decisions

**Instructors and students share one table.** Both are users who log in with an email and a password and have a name and a surname. So I created a `User` model with two subclasses, `Instructor` and `Student`, stored in the same `users` table with a `type` column (single-table inheritance). This way the validations for the name, the email and the password are written only once. The requirement that an email is unique over all students and the instructor becomes a normal uniqueness validation, backed by a unique index on the column. A new kind of user, for example registry staff, could later be added as another subclass.

**Enrollments.** A student is registered in a course through an `Enrollment`, which is one line of the class roster, and grades belong to the enrollment. Because of this, removing a student from a course also removes his/her grades in that course, and a grade can only be entered for a student who is registered in the course.

**Course code and semester.** A `Course` record represents one offering of a course in a semester, e.g. "CS101, Introduction to programming, Fall 2016". The specification requires the code to be unique, but the Submit Grade API identifies a course by code _and_ semester. That only makes sense if the same code can appear in different semesters, so I made the pair (code, semester) unique. CS101 can then be offered again in Fall 2025 without clashing with CS101 in Fall 2024.

**Semester format.** A semester may be at most 10 characters long, but "Spring 2026" has 11. I therefore write semesters as `Fall 2025`, `Spr 2026` and `Sum 2026`. The course form offers them in a drop-down list, so a wrong value cannot be typed. A small `Semester` class turns a semester into a number so semesters can be sorted in time, which is needed for the "last five semesters" on the welcome page and for the semester range of the transcript API. I took "last five semesters" to mean the five most recent semesters in which courses were offered, ignoring semesters that are planned for the future.

**Overall grade.** The overall grade is the weighted average Σ(weight × grade) / Σ(weight), taken over the assessment items that have been graded so far. When every item is graded and the weights add up to 100%, this gives exactly the result of the example in the specification: 0.25×80 + 0.35×70 + 0.40×90 = 80.5. During the semester, when only some items are graded, it shows the student's current average instead of counting the missing grades as zero. The calculation is a single method, `Enrollment#overall_grade`, used everywhere the overall grade appears.

**Weights.** Each weight is a number between 0 and 1. The specification says the weights of a course are _expected_ to add up to 100%, so I did not make this a validation; the instructor may be in the middle of defining the items. Instead, the course pages show the total of the weights, with a warning while it is not 100%.

**Grades above 100.** Grades go from 0 to 120 as required, which allows bonus points. A student's overall grade can therefore also be higher than 100.

**Statistics.** The statistics popup on the welcome page shows the count, minimum, maximum, mean and standard deviation of the students' overall grades in the course. I chose overall grades rather than the individual scores, because mixing a 15% assignment with a 40% final exam would not give meaningful numbers.

**Login and access control.** The `SessionsController` checks the email and password with `User.authenticate` and keeps the user's id in the session. Before each request, `set_current_user` loads the logged-in user into `@current_user`, and the filters `enforce_login`, `enforce_instructor` and `enforce_student` protect the pages. Passwords are never stored in plain text: `has_secure_password` stores a bcrypt hash. An instructor can only reach his/her own courses, because they are always looked up through `@current_user.courses`. In the same way, a student can only see his/her own enrollments.

### 1.4 DRY across the API and the user interface

I avoided writing the same logic twice for the web pages and the API:

| What                        | Written once in                                                    | Used by                                           |
| --------------------------- | ------------------------------------------------------------------ | ------------------------------------------------- |
| Validations                 | the models                                                         | the HTML forms and the API                        |
| Students ICRUD              | `StudentsController`, which answers HTML or JSON with `respond_to` | the student pages and the students API            |
| Logged-in user              | `ApplicationController#set_current_user` (session or HTTP Basic)   | every filter, for the pages and the API           |
| Overall grade               | `Enrollment#overall_grade`                                         | roster, student pages, statistics, transcript API |
| Grade lookup                | `Grade.for_entry` and the `Grade` validations                      | Submit Grade API (same rules as the grade form)   |
| Form fields, error messages | the partials `shared/_user_fields` and `shared/_errors`            | all the forms                                     |
| User as JSON                | `User#as_json`, which hides the password hash                      | students API, transcript API                      |

### 1.5 Rich client functionality

The JavaScript is written with jQuery and is unobtrusive: the pages also work without it.

- **Semester filter (`course_filter.js`).** When the welcome page loads, the script reads the semester of each row of the course table (from its `data-semester` attribute) and builds a combo box above the table. Choosing a semester hides the courses of the other semesters. The filtering happens completely in the browser, without contacting the server.
- **Statistics popup (`statistics_popup.js`).** Clicking **Statistics** sends an AJAX request to `/welcome/courses/:id/statistics`. For AJAX requests the controller renders only the `_statistics` partial (`render(:partial => 'statistics') if request.xhr?`), and the script shows that HTML in a hidden `<div>` that acts as a popup, with a Close link. Without JavaScript, the same link opens the statistics as a normal page.
- **Delete confirmation (`confirm.js`).** Delete buttons are small forms; the script asks for confirmation before sending them.

The scripts live in `app/javascript` and are loaded with importmap.

### 1.6 Error handling

When a form contains invalid data, it is shown again with the list of problems above it. Requests for records that do not exist, or that belong to another instructor, are handled by `rescue_from ActiveRecord::RecordNotFound`. Instead of an error page, the user sees a short message and is sent back to his/her main page. Trying to open a page without the right role redirects with "You are not allowed to see that page." The API answers with a JSON error and the matching status code (401, 403, 404 or 422). In production, simple error pages (400, 404, 422, 500) replace the default ones.

### 1.7 Limitations and possible improvements

- Changing the password on the personal info page does not ask for the current password.
- Students cannot edit their own personal information; only the instructor manages student accounts.
- The API uses HTTP Basic authentication. A production system should use tokens instead, so the password is not sent with every request.
- The free PostgreSQL database on Render expires after a limited time, so it would have to be moved to a paid plan for real use.

---

## 2. Database ER diagram

```mermaid
erDiagram
    USERS ||--o{ COURSES : "teaches (instructor_id)"
    USERS ||--o{ ENROLLMENTS : "is registered (student_id)"
    COURSES ||--o{ ENROLLMENTS : "has roster"
    COURSES ||--o{ ASSESSMENT_ITEMS : "defines"
    ENROLLMENTS ||--o{ GRADES : "receives"
    ASSESSMENT_ITEMS ||--o{ GRADES : "is graded by"

    USERS {
        integer id PK
        string type "Instructor or Student"
        string name "max 30"
        string surname "max 30"
        string email UK "unique over all users"
        string password_digest "bcrypt"
    }
    COURSES {
        integer id PK
        integer instructor_id FK "users.id"
        string code "5-6 chars, unique per semester"
        string name "max 50"
        string semester "max 10, e.g. Fall 2025"
        text catalog_data "optional, max 500"
    }
    ASSESSMENT_ITEMS {
        integer id PK
        integer course_id FK
        string title "max 30, unique per course"
        float weight "between 0 and 1"
    }
    ENROLLMENTS {
        integer id PK
        integer student_id FK "users.id"
        integer course_id FK
    }
    GRADES {
        integer id PK
        integer enrollment_id FK
        integer assessment_item_id FK
        integer score "0..120"
    }
```

Every table also has the `created_at` and `updated_at` timestamps. The database enforces these unique indexes:

- `users.email`
- `courses(code, semester)`
- `assessment_items(course_id, title)`
- `enrollments(student_id, course_id)`
- `grades(enrollment_id, assessment_item_id)`

The associations in the models are:

```ruby
class Instructor < User
  has_many :courses
end

class Student < User
  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments
end

class Course < ApplicationRecord
  belongs_to :instructor
  has_many :assessment_items, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments
end

class Enrollment < ApplicationRecord
  belongs_to :student
  belongs_to :course
  has_many :grades, dependent: :destroy
end

class Grade < ApplicationRecord
  belongs_to :enrollment
  belongs_to :assessment_item
end
```

---

## 3. Project documentation

### 3.1 Project structure

```
app/models/          user.rb, instructor.rb, student.rb, course.rb, assessment_item.rb,
                     enrollment.rb, grade.rb, semester.rb
app/controllers/     application, sessions, welcome, instructors, profiles, students, courses,
                     assessment_items, enrollments, grades, my_courses,
                     transcripts (API), grade_submissions (API)
app/views/           layouts/application.html.haml (header shown on every page)
                     shared/_errors, shared/_user_fields
                     one folder per controller
app/assets/          stylesheets/application.css
app/javascript/      application.js, course_filter.js, statistics_popup.js, confirm.js
config/routes.rb     all the URLs of the application
config/importmap.rb  JavaScript files loaded by the browser
db/migrate/          5 migrations, one per table
db/seeds.rb          sample data
render.yaml          Render deployment (database + web service)
```

### 3.2 Pages

| Who        | Page                                                                                                      | URL                                                     |
| ---------- | --------------------------------------------------------------------------------------------------------- | ------------------------------------------------------- |
| Anyone     | Welcome: courses of the last five semesters, enrolled students, semester filter, roster links, statistics | `/welcome` (also `/`)                                   |
| Anyone     | Login, logout                                                                                             | `/login`, `DELETE /logout`                              |
| Instructor | Main page: personal info, courses, students, welcome page                                                 | `/instructor`                                           |
| Instructor | Personal info (view, edit)                                                                                | `/profile`, `/profile/edit`                             |
| Instructor | Students (create, view, edit, delete)                                                                     | `/students`                                             |
| Instructor | Courses (create, view, edit, delete); the course page lists the assessment items and links to the roster  | `/courses`                                              |
| Instructor | Assessment items (add, edit, delete)                                                                      | `/courses/:course_id/assessment_items/...`              |
| Instructor | Class roster (list, add, remove students)                                                                 | `/courses/:course_id/enrollments`                       |
| Instructor | Grades of a student in a course (list, add, edit, delete)                                                 | `/courses/:course_id/enrollments/:enrollment_id/grades` |
| Student    | Main page: registered courses with the overall grade                                                      | `/student`                                              |
| Student    | Grades in one course (read only)                                                                          | `/student/courses/:id`                                  |

### 3.3 User stories

| User story                                                                               | Implementation                                                          |
| ---------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| The welcome view `/welcome` handles the public functionality                             | `WelcomeController#index`                                               |
| When not logged in, any other URL redirects to the login page                            | the `enforce_login`, `enforce_instructor` and `enforce_student` filters |
| After logging in, the instructor goes to the instructor's main page                      | `SessionsController#create`                                             |
| From the main page: personal info, courses, students, welcome page                       | `instructors/home.html.haml`                                            |
| Personal info: change name, surname, email or password                                   | `ProfilesController` (leaving the password empty keeps the old one)     |
| Students index: all the CRUD functionality                                               | `StudentsController`                                                    |
| Courses index: all the CRUD functionality; the course view links to its roster           | `CoursesController`                                                     |
| Roster: list, add and delete students (no update); link to each student's grades         | `EnrollmentsController` (`index`, `create`, `destroy`)                  |
| Grades: list, add, update, delete                                                        | `GradesController`                                                      |
| After logging in, the student sees his/her courses with the overall grade                | `MyCoursesController#index`                                             |
| A link shows the student's grades in a course; no modifications possible                 | `MyCoursesController#show`                                              |
| Logging out goes back to the welcome page                                                | `SessionsController#destroy`                                            |
| Header "Logged as student/instructor: XXX YYY, click here to logout" or "Not logged in." | `layouts/application.html.haml`                                         |

### 3.4 Validations

| Model          | Rule                                                                              | Implementation                                                          |
| -------------- | --------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| User           | name, surname, email and password present                                         | `presence`, `has_secure_password`                                       |
| User           | name and surname at most 30 characters; together at most 50                       | `length`, `full_name_at_most_50`                                        |
| User           | email checked with a regular expression                                           | `VALID_EMAIL_REGEX`                                                     |
| User           | password: at least 8 characters, an uppercase letter, a lowercase letter, a digit | `VALID_PASSWORD_REGEX`                                                  |
| User           | email unique over all students and the instructor                                 | one users table, `uniqueness`, unique index (emails saved in lowercase) |
| Course         | code, name and semester present                                                   | `presence`                                                              |
| Course         | code of 5 or 6 characters, unique                                                 | `length: { in: 5..6 }`, unique within the semester                      |
| Course         | name ≤ 50, semester ≤ 10, catalog data ≤ 500 characters                           | `length`, plus the semester format                                      |
| AssessmentItem | title and weight present; title ≤ 30 characters and unique in the course          | `presence`, `length`, `uniqueness` with `scope: :course_id`             |
| AssessmentItem | weight between 0 and 1                                                            | `numericality`                                                          |
| Grade          | grade present, an integer between 0 and 120                                       | `numericality: { only_integer: true, ... }`                             |

### 3.5 Seed data

`db/seeds.rb` fills the database with:

- 2 instructors and 12 students;
- 13 courses over 7 semesters, from Fall 2023 to Fall 2026;
- 3 to 5 assessment items per course, always adding up to 100%;
- 6 to 9 students in each course;
- about 380 grades.

The student Ana Hoxha has the grades of the example in the specification (80, 70 and 90) in CS201, Spr 2025, so her overall grade there is 80.5. All accounts use the password `Password1`.

---

## 4. API documentation

- **Format:** JSON. Requests with a body need the header `Content-Type: application/json`.
- **Authentication:** HTTP Basic with the user's email and password, e.g. `curl -u email:password ...`.
- **Errors:** `401` not logged in or wrong password, `403` not allowed, `404` not found, `422` invalid data.

### 4.1 Student transcript

`GET /students/:id/transcript?start_semester=Fall%202024&end_semester=Spr%202026`

- **Parameters:** the student id (required, part of the URL); `start_semester` and `end_semester` (optional).
- **Access:** any instructor, or the student whose transcript it is. Other students get `403`.
- **Result:** the student's courses grouped per semester, oldest first:

```json
{
  "student": {
    "id": 3,
    "name": "Ana",
    "surname": "Hoxha",
    "email": "ana.hoxha@students.gradebook.edu",
    "...": "..."
  },
  "semesters": [
    {
      "semester": "Spr 2025",
      "courses": [
        { "code": "CS201", "name": "Data Structures", "overall_grade": 80.5 },
        { "code": "CS340", "name": "Web Development", "overall_grade": 49.25 }
      ]
    }
  ]
}
```

A semester that does not have the form `Fall 2025`, `Spr 2026` or `Sum 2026` gives `422`.

### 4.2 Submit grades

`POST /grade_submissions` (instructor only)

```json
{
  "grades": [
    {
      "student_id": 3,
      "course_code": "CS201",
      "semester": "Spr 2025",
      "assessment_title": "Project",
      "grade": 88
    },
    {
      "student_id": 4,
      "course_code": "CS201",
      "semester": "Spr 2025",
      "assessment_title": "Final Exam",
      "grade": 75
    }
  ]
}
```

- The course must belong to the logged-in instructor, and the student must be registered in it.
- If the student already has a grade for that assessment item, it is updated; otherwise a new grade is created.
- Each entry is saved on its own. The response is `201` when all entries were saved. Otherwise it is `422` with the list of entries that failed, where `entry` is the position in the list, starting from 0:

```json
{
  "saved": 1,
  "errors": [
    { "entry": 1, "message": "Grade must be less than or equal to 120" }
  ]
}
```

### 4.3 Students (ICRUD)

Instructor only. These are the same URLs as the student pages, with `.json` added.

| Operation | Request                                                                            | Response                       |
| --------- | ---------------------------------------------------------------------------------- | ------------------------------ |
| Index     | `GET /students.json`                                                               | `200` and the list of students |
| Create    | `POST /students.json` with `{"student": {"name", "surname", "email", "password"}}` | `201` and the new student      |
| Read      | `GET /students/:id.json`                                                           | `200` and the student          |
| Update    | `PATCH /students/:id.json` with `{"student": {...}}`                               | `200` and the student          |
| Delete    | `DELETE /students/:id.json`                                                        | `204`                          |

The password hash is never included in the responses. Invalid data gives `422` with `{"errors": [...]}`.

---

## 5. Deployment

In development the application uses SQLite. In production it runs on Render with a PostgreSQL database (`config/database.yml` reads the `DATABASE_URL` provided by Render). The file `render.yaml` describes the deployment and creates two things:

- the PostgreSQL database `gradebook-db`;
- the web service `gradebook`. On every deploy it runs `bin/render-build.sh`, which installs the gems, compiles the assets, runs the migrations and loads the seed data, and then starts the Puma web server.

The seed data is only loaded when the database is empty, so later deploys keep the existing data.
