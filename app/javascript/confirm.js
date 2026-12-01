// Delete buttons are forms with data-confirm: ask before sending them.
$(document).on('submit', 'form[data-confirm]', function() {
    return confirm($(this).attr('data-confirm'));
});
