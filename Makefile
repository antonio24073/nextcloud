include ./.env
export

mkdir:
	- mkdir -p ${VOL}/${STACK}/mariadb/data
	- mkdir -p ${VOL}/${STACK}/nextcloud/html

rmdir:
	- sudo rm -Rf ${VOL}/${STACK}/mariadb
	- sudo rm -Rf ${VOL}/${STACK}/nextcloud

perm:
	- docker service ps -q ${STACK}_db -f desired-state=running | \
	while read NODE; do for f in $$NODE; do docker inspect --format '{{.Status.ContainerStatus.ContainerID}}' $$f; done | \
	while read CONTAINER; do docker exec -u 0 $$CONTAINER chown -R mysql:mysql /var/lib/mysql; \
	done; \
	done;

	- docker service ps -q ${STACK}_app -f desired-state=running | \
	while read NODE; do for f in $$NODE; do docker inspect --format '{{.Status.ContainerStatus.ContainerID}}' $$f; done | \
	while read CONTAINER; do docker exec -u 0 $$CONTAINER chown -R www-data:www-data /var/www/html; \
	done; \
	done;

up:
	- docker stack deploy -c ./docker-compose${DOCKER_COMPOSE_NAME}.yml ${STACK};

rm:
	- docker rm ${STACK} -f
	- docker stack rm ${STACK}