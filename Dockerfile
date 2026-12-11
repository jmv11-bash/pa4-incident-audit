FROM python:3.12-slim
ARG SEED=18
LABEL org.bytown.seed=$SEED
LABEL org.bytown.course=NET2008
WORKDIR /app
COPY linkwatch.py server.py ./
COPY data/ ./data/
EXPOSE 8818
CMD ["python", "server.py"]
