#!/usr/bin/env python3
"""Capture dated excerpts from official Google Play and AdMob documentation."""

from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from html.parser import HTMLParser
from pathlib import Path
import re
import sys
from urllib.parse import urljoin, urlsplit
from urllib.request import Request, urlopen


SOURCES = (
    ('Target API', 'https://support.google.com/googleplay/android-developer/answer/11926878?hl=en',
     r'API level 3[567]|2026|2027'),
    ('Billing versions', 'https://developer.android.com/google/play/billing/deprecation-faq?hl=en',
     r'August 31, 2027|November 1, 2027|Billing Library version 8'),
    ('Families SDK list', 'https://support.google.com/googleplay/android-developer/answer/9283445?hl=en',
     r'(?:Google Mobile Ads|Google AdMob|play-services-ads|24\.[0-9]+\.[0-9]+|certification is not)'),
    ('AdMob SDK Index', 'https://play.google.com/sdks/details/com-google-android-gms-play-services-ads?version=24.9.0',
     r'24\.9\.0|policy issues|policy violation|issues reported|Google Mobile Ads'),
    ('Families policy', 'https://support.google.com/googleplay/android-developer/answer/9893335?hl=en',
     r'5 seconds|certified ads SDK|unknown age|neutral age|interest-based'),
    ('16 KB page size', 'https://developer.android.com/guide/practices/page-sizes?hl=en',
     r'November 1[ a-z,]*2025|starting November|16\s*KB|16\s*KiB'),
    ('UMP', 'https://developers.google.com/admob/android/privacy?hl=en',
     r'requestConsentInfoUpdate|canRequestAds|privacy options entry point'),
    ('AdMob SDK lifecycle', 'https://developers.google.com/admob/android/deprecation?hl=en',
     r'Q[1-4] 202[678]|24\.x\.x|24\.x'),
    ('Interstitial placement', 'https://support.google.com/admob/answer/6201362?hl=en',
     r'every two|natural break|no more than one'),
    ('Child-directed ad requests', 'https://developers.google.com/admob/android/targeting?hl=en',
     r'child-directed treatment|under the age of consent|TAG_FOR_CHILD_DIRECTED_TREATMENT_TRUE'),
)


class PageText(HTMLParser):
    def __init__(self):
        super().__init__()
        self.parts = []
        self.hidden = set()
        self.links = []
        self.anchor = None
        self.in_row = False

    def handle_starttag(self, tag, attrs):
        if tag == 'tr':
            self.in_row = True
            self.parts.append('\n')
        if tag == 'a' and not self.hidden:
            self.anchor = (dict(attrs).get('href', ''), [])
        if tag in {'script', 'style', 'svg'}:
            self.hidden.add(tag)

    def handle_endtag(self, tag):
        self.hidden.discard(tag)
        if tag == 'a' and self.anchor:
            href, parts = self.anchor
            self.links.append((href, ' '.join(''.join(parts).split())))
            self.anchor = None
        if tag in {'td', 'th'}:
            self.parts.append(' | ')
        if tag == 'tr':
            self.in_row = False
            self.parts.append('\n')
        elif tag in {'p', 'li', 'h1', 'h2', 'h3', 'h4', 'br'}:
            self.parts.append(' ' if self.in_row else '\n')

    def handle_data(self, data):
        if not self.hidden:
            self.parts.append(re.sub(r'\s+', ' ', data))
            if self.anchor:
                self.anchor[1].append(data)


def collect(source):
    label, url, pattern = source
    try:
        request = Request(url, headers={'User-Agent': 'Mozilla/5.0', 'Accept-Language': 'en'})
        with urlopen(request, timeout=20) as response:
            parser = PageText()
            parser.feed(response.read().decode('utf-8', errors='replace'))
    except (OSError, ValueError) as error:
        return label, url, [f'Source unavailable: {error}']
    rows = [' '.join(row.split()) for row in ''.join(parser.parts).splitlines()]
    excerpts = []
    for row in rows:
        match = re.search(pattern, row, re.IGNORECASE)
        if match:
            start = max(match.start() - 150, 0) if len(row) > 400 else 0
            excerpt = row[start:start + 400]
            if excerpt not in excerpts:
                excerpts.append(excerpt)
    if label.startswith('Families'):
        list_links = []
        for href, link_text in parser.links:
            if not re.search(r'\bhere\b|list|certified Ads SDK', link_text, re.IGNORECASE):
                continue
            link = urljoin(url, href)
            if urlsplit(link).hostname in {'support.google.com', 'play.google.com', 'families.googleplay.dev'}:
                entry = f'{link_text}: {link}'
                if 'SDK' in link_text or link_text == 'here':
                    if entry not in list_links:
                        list_links.append(entry)
        excerpts += list_links[:6]
    return label, url, excerpts[:14] or ['Source opened. No matching excerpt found.']


def main():
    lines = ['# Official Google Play and AdMob sources', '',
             f'Retrieved on {datetime.now(timezone.utc):%Y-%m-%d} UTC.', '']
    with ThreadPoolExecutor(max_workers=8) as executor:
        for label, url, excerpts in executor.map(collect, SOURCES):
            lines.extend([f'## {label}', '', url, ''])
            lines.extend(f'> {excerpt}' for excerpt in excerpts)
            lines.append('')
            notice = '\n'.join(excerpts).replace('%', '%25').replace('\r', '%0D').replace('\n', '%0A')
            print(f'::notice title={label}::{notice}')
    Path(sys.argv[1]).write_text('\n'.join(lines), encoding='utf-8')


if __name__ == '__main__':
    main()
