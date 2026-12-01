# Semesters are stored as text, e.g. 'Fall 2025', 'Spr 2026', 'Sum 2026'.
# ('Spring 2026' would have 11 characters, but a semester may have at most 10.)
class Semester
  TERMS = %w[Spr Sum Fall] # order of the terms inside a year
  FORMAT = /\A(Spr|Sum|Fall) \d{4}\z/

  # number used to sort semesters in time: 'Fall 2025' -> 20252
  def self.key(name)
    term, year = name.to_s.split
    year.to_i * 10 + TERMS.index(term).to_i
  end

  def self.current(date = Date.today)
    if date.month <= 5
      "Spr #{date.year}"
    elsif date.month <= 8
      "Sum #{date.year}"
    else
      "Fall #{date.year}"
    end
  end

  # the `count` most recent semesters among `names`, newest first (future semesters are skipped)
  def self.recent(names, count = 5, today = Date.today)
    now = key(current(today))
    names.uniq.select { |name| key(name) <= now }.sort_by { |name| key(name) }.last(count).reverse
  end

  # choices for the semester drop-down, newest first
  def self.choices
    years = (Date.today.year - 8)..(Date.today.year + 1)
    years.map { |year| TERMS.map { |term| "#{term} #{year}" } }.flatten.reverse
  end
end
