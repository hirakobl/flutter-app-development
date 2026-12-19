import argparse
import json
import re
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen

API = 'https://api.thecatapi.com/v1/images/search?limit=10&mime_types=jpg%2Cpng'
CDN = 'https://cdn2.thecatapi.com/images/'
IMAGE_ROUTE = '/api/images/'
IMAGE_NAME = re.compile(r'[A-Za-z0-9_-]{1,150}\.(?:jpe?g|png)', re.IGNORECASE)
BUILD = Path(__file__).resolve().parents[1] / 'build' / 'web'


def fetch(url, accept, limit):
    request = Request(url, headers={'Accept': accept, 'User-Agent': 'FlutterLab6/1.0'})
    for attempt in range(3):
        try:
            with urlopen(request, timeout=4) as response:
                data = response.read(limit + 1)
                if len(data) > limit:
                    raise ValueError('Upstream response exceeds size limit')
                return data, response.headers.get_content_type()
        except HTTPError as error:
            if attempt == 2 or error.code < 500:
                raise
        except (URLError, OSError):
            if attempt == 2:
                raise
    raise RuntimeError('No upstream response')


class GalleryHandler(SimpleHTTPRequestHandler):
    def do_GET(self):
        path = urlsplit(self.path).path
        if path == '/api/photos':
            self.send_photos()
        elif path.startswith(IMAGE_ROUTE):
            self.send_photo(path.removeprefix(IMAGE_ROUTE))
        else:
            super().do_GET()

    def send_photos(self):
        try:
            data, _ = fetch(API, 'application/json', 256_000)
            photos = json.loads(data)
            if not isinstance(photos, list) or len(photos) != 10:
                raise ValueError('Expected ten images from The Cat API')
            for photo in photos:
                url = photo['url']
                if url.startswith(CDN) and IMAGE_NAME.fullmatch(url.removeprefix(CDN)):
                    photo['imagePath'] = IMAGE_ROUTE + url.removeprefix(CDN)
        except (OSError, ValueError, KeyError, TypeError) as error:
            self.log_error('The Cat API request failed: %s', error)
            self.send_error(502, 'The Cat API is temporarily unavailable')
            return
        self.send_body(json.dumps(photos).encode(), 'application/json', 'no-store')

    def send_photo(self, name):
        if not IMAGE_NAME.fullmatch(name):
            self.send_error(404)
            return
        try:
            data, content_type = fetch(CDN + name, 'image/*', 12_000_000)
            if content_type not in {'image/jpeg', 'image/png', 'image/webp'}:
                raise ValueError('Unexpected image MIME type')
        except (OSError, ValueError) as error:
            self.log_error('Image request failed: %s', error)
            self.send_error(502, 'Image is temporarily unavailable')
            return
        self.send_body(data, content_type, 'public, max-age=3600')

    def send_body(self, body, content_type, cache):
        self.send_response(200)
        self.send_header('Content-Type', content_type)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', cache)
        self.end_headers()
        self.wfile.write(body)


def main():
    parser = argparse.ArgumentParser(description='Serve the Flutter gallery and relay The Cat API')
    parser.add_argument('--bind', default='127.0.0.1')
    parser.add_argument('--port', default=8086, type=int)
    args = parser.parse_args()
    if not (BUILD / 'index.html').is_file():
        parser.error('Build the Flutter web application first.')
    with ThreadingHTTPServer((args.bind, args.port), partial(GalleryHandler, directory=BUILD)) as server:
        print(f'Gallery: http://{args.bind}:{args.port}/', flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == '__main__':
    main()
