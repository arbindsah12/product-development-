# AI-Solutions Website Prototype

This prototype was built from the CET333 assignment scenario and the supplied requirements specification for the Computer Systems Engineering programme.

## Included Features

- Multi-page company website for AI-Solutions
- Home, Services, Projects, Events, Articles, and Contact pages
- Eight software service cards, past projects, customer feedback, articles, event gallery, upcoming event, and past event sections
- Contact Us form collecting name, email, phone, company, country, job title, and job details
- Client-side form validation
- XAMPP PHP and MySQL database storage for inquiries
- Password-protected admin dashboard
- Inquiry totals, country count, latest request, inquiry table, CSV export, and clear data action
- Basic AI chatbot with predefined responses and human handover guidance
- Responsive layout for desktop and mobile

## How To Run

For database storage, place this project folder inside `C:\xampp\htdocs\`, start Apache and MySQL in XAMPP, import `database.sql` in phpMyAdmin, then open the site through `http://localhost/<folder-name>/index.html`.

## Prototype Note

The contact form saves inquiries through PHP API files in the `api` folder. If the PHP/MySQL API is not available, the JavaScript keeps a browser fallback so the prototype can still be demonstrated.
