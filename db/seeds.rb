# Seeds the Gradebook with 2 instructors, 12 students, 13 courses over 7
# semesters, their assessment items, class rosters and a few hundred grades.
#
#   bin/rails db:seed
#
# Safe to run more than once: it does nothing when users already exist
# (Render runs it on every deploy). To start again: bin/rails db:reset

if User.exists?
  puts "The database already contains users - seeding skipped."
  return
end

PASSWORD = "Password1".freeze # satisfies the password rules
rng = Random.new(2026)        # fixed seed: the same "random" grades every time

# ---- Instructors -------------------------------------------------------------
instructors = [
  { name: "Arben",  surname: "Dervishi", email: "arben.dervishi@gradebook.edu" },
  { name: "Elira",  surname: "Shehu",    email: "elira.shehu@gradebook.edu" }
].map { |attrs| Instructor.create!(attrs.merge(password: PASSWORD)) }

# ---- Students ----------------------------------------------------------------
students = [
  %w[Ana Hoxha], %w[Besnik Kola], %w[Dea Leka], %w[Erion Basha],
  %w[Fjona Gjoka], %w[Gentian Marku], %w[Hana Prifti], %w[Ilir Doko],
  %w[Jona Cela], %w[Klaudio Vata], %w[Lea Duka], %w[Mario Lika]
].map do |name, surname|
  Student.create!(name: name, surname: surname, password: PASSWORD,
                  email: "#{name.downcase}.#{surname.downcase}@students.gradebook.edu")
end

# ---- Courses and assessment items --------------------------------------------
SCHEMES = {
  exams:       [["Midterm", 0.25], ["Project", 0.35], ["Final Exam", 0.40]],
  assignments: [["1st Assignment", 0.15], ["2nd Assignment", 0.15], ["Midterm", 0.20],
                ["Project", 0.20], ["Final Exam", 0.30]],
  labs:        [["Labs", 0.30], ["Midterm", 0.30], ["Final Exam", 0.40]]
}.freeze

DS_CATALOG = "This course covers the analysis, design, and implementation of data structures " \
             "including arrays, stacks, queues, linked lists, binary trees, heaps, balanced trees, " \
             "and graphs. Other topics include sorting, hashing, Java generics, unit testing, and " \
             "benchmarking. Course work involves both written homework and Java programming " \
             "assignments. Prerequisite(s): Object Oriented Programming.".freeze

# code, name, semester, instructor, assessment scheme, catalog data
course_rows = [
  ["CS101",  "Introduction to Programming",            "Fall 2023", 0, :assignments, "Variables, control flow, functions and basic object oriented programming in Python."],
  ["CS201",  "Data Structures",                        "Spr 2024",  0, :exams,       DS_CATALOG],
  ["CS101",  "Introduction to Programming",            "Fall 2024", 0, :assignments, "Variables, control flow, functions and basic object oriented programming in Python."],
  ["CS305",  "Database Systems",                       "Fall 2024", 1, :labs,        "Relational model, SQL, normalization, transactions and indexing."],
  ["CS201",  "Data Structures",                        "Spr 2025",  0, :exams,       DS_CATALOG],
  ["CS340",  "Web Development",                        "Spr 2025",  1, :assignments, "HTML, CSS, JavaScript and server-side programming for the web."],
  ["CS101",  "Introduction to Programming",            "Fall 2025", 0, :assignments, "Variables, control flow, functions and basic object oriented programming in Python."],
  ["CS350",  "Software Engineering",                   "Fall 2025", 1, :exams,       "Agile and plan-and-document processes, requirements, testing and maintenance."],
  ["MTH210", "Discrete Mathematics",                   "Spr 2026",  1, :labs,        nil],
  ["CS403",  "Engineering Advanced Web Applications",  "Spr 2026",  0, :assignments, "SaaS architecture, Ruby on Rails, REST APIs, JavaScript clients, BDD and TDD."],
  ["CS403",  "Engineering Advanced Web Applications",  "Fall 2026", 0, :assignments, "SaaS architecture, Ruby on Rails, REST APIs, JavaScript clients, BDD and TDD."],
  ["CS420",  "Machine Learning",                       "Fall 2026", 1, :exams,       "Supervised and unsupervised learning, model evaluation and neural networks."],
  ["CS450",  "Cloud Computing",                        "Fall 2026", 0, :labs,        nil]
]

courses = course_rows.map do |code, name, semester, instructor_index, scheme, catalog|
  course = instructors[instructor_index].courses.create!(code: code, name: name, semester: semester,
                                                         catalog_data: catalog)
  SCHEMES.fetch(scheme).each { |title, weight| course.assessment_items.create!(title: title, weight: weight) }
  course
end

# ---- Rosters and grades ------------------------------------------------------
# Courses of the current semester are still running: their final exam is not graded yet.
current = Semester.current.to_s
ability = students.to_h { |student| [student.id, rng.rand(55..95)] }

courses.each do |course|
  roster = students.sample(rng.rand(6..9), random: rng)
  items = course.assessment_items.to_a
  items = items.reject { |item| item.title == "Final Exam" } if course.semester == current

  roster.each do |student|
    enrollment = course.enrollments.create!(student: student)
    items.each do |item|
      score = (ability[student.id] + rng.rand(-15..15)).clamp(0, 120)
      enrollment.grades.create!(assessment_item: item, score: score)
    end
  end
end

# ---- The example from the specification --------------------------------------
# Midterm 25%, Project 35%, Final Exam 40% with grades 80, 70, 90 -> overall 80.5
ana = students.first
ds = courses.find { |course| course.code == "CS201" && course.semester == "Spr 2025" }
example = ds.enrollments.find_or_create_by!(student: ana)
{ "Midterm" => 80, "Project" => 70, "Final Exam" => 90 }.each do |title, score|
  grade = example.grades.find_or_initialize_by(assessment_item: ds.assessment_items.find_by!(title: title))
  grade.update!(score: score)
end

puts "Seeded #{Instructor.count} instructors, #{Student.count} students, #{Course.count} courses, " \
     "#{AssessmentItem.count} assessment items, #{Enrollment.count} enrollments and #{Grade.count} grades."
puts "Log in with any seeded email and the password #{PASSWORD}, e.g. #{instructors.first.email} or #{ana.email}."
