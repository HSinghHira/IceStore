---
site: https://moodle.org
source: https://github.com/moodle/moodle
keywords: [LMS, e-learning, courses, school, quiz, education, Canvas, Blackboard]
variables:
  - name: MOODLE_SITE_NAME
    group: Site
    default: "Moodle"
    description: >-
      Site name, used on the first start.
  - name: MOODLE_ADMIN_EMAIL
    group: Site
    default: "admin@example.com"
    description: >-
      Email of the admin user, used on the first start.
  - name: MOODLE_SSLPROXY
    group: Network
    default: "false"
    description: >-
      true when an HTTPS reverse proxy is in front and MOODLE_URL starts with
      https.
---

# Moodle

Moodle is the world's most used open source learning management system. Teachers build courses with lessons, files, assignments, quizzes, forums, wikis and workshops, track grades and completion, and award badges and certificates. Students learn on the web or in the Moodle app, and schools, universities and companies use it for everything from a single class to thousands of learners. This app runs Moodle with PostgreSQL inside one container and sets up the site and admin on the first start.

## Features

- Courses with lessons, files, assignments and quizzes
- Gradebook, completion tracking and reports
- Forums, chat, wikis and workshops
- Badges, certificates and competencies
- Thousands of plugins and themes
- Moodle app for phones and tablets

## How to use

1. Open the app and sign in as admin with the password from the app's log.
2. Finish the site settings and change the admin password.
3. Create a course and enrol your students.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in MOODLE_URL with your ZimaOS IP address before you install. Moodle only answers on that exact address. The first start installs Moodle, which takes a few minutes. The admin password is printed in the app's log when it is done.
