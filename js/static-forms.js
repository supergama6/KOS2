(function () {
    'use strict';

    function getFieldValue(form, fieldName) {
        var field = form.elements[fieldName];
        return field ? field.value.trim() : '';
    }

    function openContactEmail(form) {
        var firstName = getFieldValue(form, 'firstName');
        var lastName = getFieldValue(form, 'lastName');
        var phone = getFieldValue(form, 'phone');
        var subject = getFieldValue(form, 'subject') || 'Website enquiry';
        var message = getFieldValue(form, 'message');
        var body = [
            'Name: ' + [firstName, lastName].filter(Boolean).join(' '),
            'Phone: ' + phone,
            '',
            message
        ].join('\n');

        window.location.href = 'mailto:info@kosmarkets.com?subject=' +
            encodeURIComponent(subject) + '&body=' + encodeURIComponent(body);
    }

    document.addEventListener('DOMContentLoaded', function () {
        var contactForm = document.querySelector('form[data-static-contact]');
        if (contactForm) {
            contactForm.addEventListener('submit', function (event) {
                event.preventDefault();
                openContactEmail(contactForm);
            });
        }

        var demoForm = document.querySelector('form[data-demo-registration]');
        if (demoForm) {
            demoForm.addEventListener('submit', function (event) {
                event.preventDefault();
                window.location.assign('https://client.kosbackoffice.com/register/trader');
            });
        }
    });
}());
