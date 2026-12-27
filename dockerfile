FROM python:3.9-slim

WORKDIR ./folder

COPY . .

RUN pip install -r requirements.txt

RUN useradd -m demo

USER demo

EXPOSE 5000

CMD ["python", "app.py"]