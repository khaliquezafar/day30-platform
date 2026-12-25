import os, socket, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import pg8000.native as pg

VERSION = "1"

def db(sql, **args):
    con = pg.Connection(os.environ["DB_USER"], host=os.environ["DB_HOST"],
                        database=os.environ["DB_NAME"], password=os.environ["DB_PASSWORD"],
                        timeout=3)
    try:
        return con.run(sql, **args)
    finally:
        con.close()

class Shop(BaseHTTPRequestHandler):
    def answer(self, code, text):
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; version=0.0.4")
        self.end_headers()
        self.wfile.write((text + "\n").encode())

    def do_GET(self):
        if self.path == "/live":
            return self.answer(200, "ok")
        try:
            n = db("select count(*) from orders")[0][0]
        except Exception as e:
            print("database:", e, flush=True)
            return self.answer(503, "no database")
        if self.path == "/metrics":
            return self.answer(200, f"shop_orders {n}")
        self.answer(200, f"Northwind Books v{VERSION}, {n} orders, {socket.gethostname()}")

    def do_POST(self):
        db("insert into orders(item) values (:i)", i="book")
        self.answer(201, "thank you")

while True:
    try:
        db("create table if not exists orders(id serial primary key, item text)")
        break
    except Exception as e:
        print("waiting for the database:", e, flush=True)
        time.sleep(3)
ThreadingHTTPServer(("", 8080), Shop).serve_forever()
