module ApplicationHelper
  # 0.25 -> '25%'
  def percent(weight)
    number_to_percentage(weight.to_f * 100, precision: 2, strip_insignificant_zeros: true)
  end

  # 80.5 -> '80.5', nil -> '-'
  def grade_or_dash(value)
    value.nil? ? '-' : number_with_precision(value, precision: 2, strip_insignificant_zeros: true)
  end

  # Delete button: a small form sending DELETE; confirm.js asks "Are you sure?" first
  def delete_button(label, path, confirm)
    button_to label, path, method: :delete, class: 'btn btn-sm btn-outline-danger',
                           form: { class: 'd-inline', data: { confirm: confirm } }
  end
end
