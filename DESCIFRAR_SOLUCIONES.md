# Cómo descifrar las soluciones

Las respuestas están en `SOLUCIONES.md`, que se guarda **cifrado** con [git-crypt](https://github.com/AGWA/git-crypt).
Sin la clave es un fichero binario ilegible, tanto en GitHub como en tu copia. Después de la entrega de los
ejercicios recibirás la clave; con ella lo descifras en cuatro pasos.

## 1. Instala git-crypt

Con mamba, como el resto del software (ver [INSTALACION.md](INSTALACION.md)), en un entorno propio:

```bash
mamba create -n gitcrypt -c conda-forge git-crypt
mamba activate gitcrypt
git-crypt --version
```

En Ubuntu o WSL2 también vale `sudo apt install git-crypt`.

## 2. Ten el repositorio clonado con git

Hace falta un clon hecho con `git clone`; el ZIP descargado desde GitHub no sirve.

```bash
git clone https://github.com/acpicornell-teaching/nebrija-quantification-master.git
cd nebrija-quantification-master
```

Si ya lo tenías clonado, entra en la carpeta y actualízalo con `git pull`.

## 3. Guarda la clave en un fichero

Guárdala **fuera** de la carpeta del repositorio, por ejemplo en tu carpeta personal.

- Si recibes un fichero, cópialo como `~/clave.key`.
- Si recibes una línea de texto, conviértela en el fichero:

  ```bash
  echo 'TEXTO_RECIBIDO' | base64 --decode > ~/clave.key
  ```

## 4. Descifra

Dentro de la carpeta del repositorio:

```bash
git-crypt unlock ~/clave.key
```

Si todo va bien no imprime nada. Desde ese momento `SOLUCIONES.md` se lee como cualquier otro fichero:

```bash
less SOLUCIONES.md
```

A partir de aquí, activa el entorno `gitcrypt` cada vez que uses git en esta carpeta.

## Si algo falla

| Mensaje | Qué hacer |
|---------|-----------|
| `Error: Working directory not clean.` | Has modificado algún fichero del repositorio. Ejecuta `git stash`, repite `git-crypt unlock ~/clave.key` y recupera tus cambios con `git stash pop` |
| `git-crypt: command not found` | Activa el entorno: `mamba activate gitcrypt` |
| `SOLUCIONES.md` sigue ilegible | Comprueba que ejecutas el comando dentro de la carpeta del repositorio y que la clave es la de este curso |
