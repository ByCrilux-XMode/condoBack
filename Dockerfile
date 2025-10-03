FROM continuumio/miniconda3

# 🔹 Instalar dependencias de sistema necesarias para compilar psycopg2 y otras libs
RUN apt-get update && apt-get install -y \
    libgl1 \
    libglib2.0-0 \
    libpq-dev gcc \
    && rm -rf /var/lib/apt/lists/*
RUN conda create -n myenv python=3.10 -y

# Copiar el requirements primero
COPY requirement.txt /app/requirement.txt
WORKDIR /app

# Instalar dependencias del proyecto
RUN conda run -n myenv pip install -r requirement.txt

# Instalar dlib y face-recognition desde conda-forge
RUN conda run -n myenv conda install -c conda-forge dlib=19.24.0 face_recognition -y

# Copiar el resto del proyecto
COPY . /app

# Exponer el puerto
EXPOSE 8080
# Comando por defecto al iniciar el contenedor
#CMD ["conda", "run", "--no-capture-output", "-n", "myenv", "python", "manage.py", "runserver", "0.0.0.0:8080"] desarrollo
CMD ["conda", "run", "--no-capture-output", "-n", "myenv", "gunicorn", "--bind", "0.0.0.0:8080", "condominio.wsgi:application"]
# El flag --no-capture-output es para que los logs se vean en la consola
# El flag -u es para que la salida de Python no esté en buff
# Comando para arrancar Django con Gunicorn
#CMD ["gunicorn", "--bind", "0.0.0.0:8080", "condominio.wsgi:application"]
#CMD ["python", "manage.py", "runserver", "0.0.0.0:8080"]