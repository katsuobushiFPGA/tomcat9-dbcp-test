import threading
import urllib.request
import time
import sys
import os

# Configuration
DEFAULT_URL = "http://localhost:8080/?sleep=2000"
URL = os.environ.get("TARGET_URL", DEFAULT_URL)
CONCURRENCY = 30  # Number of concurrent requests
TIMEOUT = 15 # Timeout for HTTP request

success_count = 0
error_count = 0
lock = threading.Lock()

def make_request(id):
    global success_count, error_count
    try:
        # print(f"Thread {id} starting...")
        with urllib.request.urlopen(URL, timeout=TIMEOUT) as response:
            body = response.read().decode('utf-8')
            if "Connection successful!" in body:
                with lock:
                    success_count += 1
                # print(f"Thread {id} success")
            else:
                with lock:
                    error_count += 1
                print(f"Thread {id} failed: Content check failed")
    except Exception as e:
        with lock:
            error_count += 1
        print(f"Thread {id} error: {e}")

def run_test():
    print(f"Starting test with {CONCURRENCY} concurrent requests...")
    print(f"Target URL: {URL}")
    
    threads = []
    start_time = time.time()

    for i in range(CONCURRENCY):
        t = threading.Thread(target=make_request, args=(i,))
        threads.append(t)
        t.start()

    for t in threads:
        t.join()

    end_time = time.time()
    duration = end_time - start_time

    print("-" * 30)
    print(f"Test finished in {duration:.2f} seconds")
    print(f"Total Requests: {CONCURRENCY}")
    print(f"Success: {success_count}")
    print(f"Errors: {error_count}")
    print("-" * 30)

if __name__ == "__main__":
    if len(sys.argv) > 1:
        CONCURRENCY = int(sys.argv[1])
    run_test()
