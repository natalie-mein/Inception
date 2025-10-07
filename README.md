# Inception

<p align="center" width="100%">
    <img width="33%" src="https://github.com/Arcane-Jill/images/blob/main/inceptionm.png">
</p>

## Project overview

The project is a part of the [Hive Helsinki](https://www.hive.fi/en/curriculum) core curriculum. The goal of **Inception** is to broaded our knowledge of systems administration, using Docker.
It is a DevOps project where we had to set up a small containerized infrastructure with different services.

```[!NOTE]
I have included the *secrets* folder and the *.env* file in this project just for completeness, but these should never be included in a 'real' project.```

### Infrastructure
* ```Nginx``` as a reverse proxy, handling HTTPS(TLS1.2/1.3)
* ```Wordpress``` running with PHP-FPM, without NGINX
* ```MariaDB``` as the database backend, also without NGINX
* 
## Purpose
The aims of this project were to build a secure, modular and reproducible infrastructure using Docker, orchestrated woth docker compose.
The project represents best practices in service isolation, data persistence and environment management.

### Project Structure
Each service is isolated, so the project is very modular and scalable.
```
├── Makefile
├── secrets
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs
    ├── docker-compose.yml
    └── requirements
        ├── mariadb
        │   ├── conf
        │   │   └── mariadb.cnf
        │   ├── Dockerfile
        │   └── tools
        │       └── entrypoint.sh
        ├── nginx
        │   ├── conf
        │   │   └── nginx.conf
        │   ├── Dockerfile
        │   └── tools
        │       └── entrypoint.sh
        └── wordpress
            ├── conf
            │   └── www.conf
            ├── Dockerfile
            └── tools
                └── entrypoint.sh

```




