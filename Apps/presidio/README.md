---
site: https://microsoft.github.io/presidio/
source: https://github.com/data-privacy-stack/presidio
screenshots: [Text anonymization]
keywords: [PII, anonymization, data privacy, GDPR, redaction, NLP, de-identification]
variables:
  - name: WORKERS
    group: Performance
    default: "1"
    description: >-
      Number of worker processes for each API.
---

# Presidio

Presidio detects personal information in text, such as names, phone numbers, emails, credit cards, addresses and national ID numbers, using named-entity recognition, regular expressions and checksums, and then masks, replaces, hashes or encrypts it. This app runs the two Presidio services from Microsoft's official images. The Analyzer on port 8439 finds the entities and the Anonymizer on port 8440 removes them, so you can clean data before sending it to an AI model or sharing logs.

## Features

- Detects names, phone numbers, emails, cards, IBANs, IDs and more
- Over 50 built-in recognizers plus your own patterns
- Replace, mask, redact, hash or encrypt what it finds
- Reversible encryption with a key you choose
- English NLP model included
- Plain REST APIs, easy to call from scripts and AI pipelines

## How to use

1. Send text to the Analyzer at http://[ZIMAOS-IP-ADDRESS]:8439/analyze with a JSON body like text and language en.
2. Send the text and the Analyzer's results to the Anonymizer at http://[ZIMAOS-IP-ADDRESS]:8440/anonymize.
3. Use the returned text, with the personal data replaced.

## Before you install

Presidio has no web page. It is two REST APIs, the Analyzer on port 8439 and the Anonymizer on port 8440, for your scripts, n8n flows or AI tools. Anyone who can reach the ports can use the APIs, so keep them on your home network.
