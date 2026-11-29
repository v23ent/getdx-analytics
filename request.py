import requests
import traceback
import psycopg

URL = "https://jsonplaceholder.typicode.com/users"

try:
    response = requests.get(URL)
    response.raise_for_status()

    print(f'Status: {response.status_code}')

    json = response.json()

    with psycopg.connect("dbname=analytics user=postgres password=postgres host=localhost") as pg:
        for el in json:
            pg.execute(f'''
                INSERT INTO users (id, name, username, email, phone) VALUES (
                    {el['id']},
                    '{el['name']}',
                    '{el['username']}',
                    '{el['email']}',
                    '{el['phone']}'
                )
                ON CONFLICT(id)
                DO UPDATE SET 
                    name = EXCLUDED.name, username = EXCLUDED.username, email = EXCLUDED.email
            ''')
            pg.commit()

except Exception as e:
    print(e)
    traceback.print_exc()