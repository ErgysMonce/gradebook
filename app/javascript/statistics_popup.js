// "Statistics" links on the welcome page open the statistics of the course
// in a popup, loaded with AJAX.
var StatisticsPopup = {
    setup: function() {
        // add hidden 'div' to end of page to display popup:
        var popupDiv = $('<div id="statisticsInfo" class="card shadow"></div>');
        popupDiv.hide().appendTo($('body'));
        $(document).on('click', '#courses a.statistics', StatisticsPopup.getStatistics);
    }
    ,getStatistics: function() {
        $.ajax({type: 'GET',
            url: $(this).attr('href'),
            timeout: 5000,
            success: StatisticsPopup.showStatistics,
            error: function(xhrObj, textStatus, exception) { alert('Could not load the statistics, please try again.'); }
        });
        return(false); // do not follow the link
    }
    ,showStatistics: function(data, requestStatus, xhrObject) {
        $('#statisticsInfo').html(data).show();
        // make the Close link in the popup work
        $('#closeLink').click(StatisticsPopup.hideStatistics);
        return(false);
    }
    ,hideStatistics: function() {
        $('#statisticsInfo').hide();
        return(false);
    }
};
$(StatisticsPopup.setup);
