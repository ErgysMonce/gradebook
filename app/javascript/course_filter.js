// Combo box on the welcome page that shows only the courses of one semester
// (client-side filtering, no request to the server).
var CourseFilter = {
    filter: function() {
        // 'this' is the select box that changed
        var semester = $(this).val();
        $('#courses tbody tr').each(function() {
            $(this).toggle(semester === '' || $(this).attr('data-semester') === semester);
        });
    },
    setup: function() {
        if ($('#courses').length === 0) { return; }
        // build the combo box from the semesters in the table
        var select = $('<select id="semester" class="form-select w-auto d-inline-block ms-2"><option value="">All semesters</option></select>');
        var semesters = [];
        $('#courses tbody tr').each(function() {
            var semester = $(this).attr('data-semester');
            if (semesters.indexOf(semester) === -1) {
                semesters.push(semester);
                select.append($('<option></option>').val(semester).text(semester));
            }
        });
        $('<div class="mb-3"><label for="semester" class="fw-bold">Semester:</label></div>').append(select).insertBefore('#courses');
        $('#semester').change(CourseFilter.filter);
    }
};
$(CourseFilter.setup); // run setup function when document ready
