
REPONAME="sirajudheenam"
# docker login
DIGEST=$(docker image inspect ${REPONAME}/basket-service:latest | jq -r '.[].RepoDigests[]' | awk -F@ '{print $2}')
# dig=$(!!)
echo "DIGEST: $DIGEST"
URL='https://hub.docker.com/v2/repositories/'${REPONAME}'/basket-service/tags'
echo "URL: $URL"
VERSION=$(
  curl -s "$URL" -H "Content-Type: application/json" |
  jq -r --arg digest "$DIGEST" '
    .results[]
    | select(.digest == $digest)
    | .name
  '
)


echo $VERSION