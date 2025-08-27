# Desafio Técnico Backend
Esse repositório tem como objetivo a resolução do desafio técnico backend para passar com êxito em suas fases de aplicação.


# Como rodar o projeto
A princípio, é recomendado que se passe os dados do arquivo `.env.example` para `.env`. Para isso, utilize:
**Em distribuições Linux:**
```
cp .env.example .env
```
**Em distribuições Windows:**
```
copy .env.example .env
```
## No docker
```
docker compose up 
```

## Diretamente na máquina

### Instalar as dependências
```
bundle install
```
### Rodar o Sidekiq
```
bundle exec sidekiq
```
### Rodar o Rails
```
bundle exec rails s
```
### Em ambos os casos, o projeto irá rodar na porta [3000](localhost:3000)
## Como rodar os testes
```
bundle exec rspec
```

## Como ver o coverage dos testes
```
xdg-open coverage/index.html
```
Obs: É necessário ter o Simplecov instalado e ter rodado os testes;

## Troubleshooting

### Caso você tenha o PostgreSQL instalado na máquina e rodando, ao rodar o container com a mesma porta, você pode ter conflito, então, rode:
```
sudo systemctl stop postgresql
```
(ou pare sua execução manualmente pela interface)

### Caso você tenha o Redis instalado na máquina e rodando, ao rodar o container com a mesma porta, você pode ter conflito, então, rode:
```
sudo systemctl stop redis
```
(ou pare sua execução manualmente pela interface)

## Detalhes
1. Atualmente, foi definido na `sidekiq.yml` que a verificação deverá ocorrer a cada hora. Isso pode ser modificado alterando o atributo "cron", colocando, por exemplo: `*/1 * * * *` para que ele seja executado a cada 1min;
2. Algumas bibliotecas foram adicionadas para fins de testes, como a `factory_bot_rails`, para minimizar a repetição de criação de entidades (aplicando DRY), `faker` para simulação de dados pertinente e `simplecov`, para que eu pudesse verificar se os casos de testes estavam cobrindo totalmente os módulos;
3. Embora o `simplecov` tenha sido usado em testes, ele não está sendo executado dentro do container, apenas localmente, pois seria uma dependencia a mais que não seria acessada em produção, a tornando irrelevante;
4. Foi utilizado de `rubocop` para que o código ficasse num padrão desejado de lint;
5. Foi utilizado de `brakeman` para verificar a segurança do código implementado;
6. Para fins de optimização, verifiquei que o puma.rb já está configurado de maneira funcional, e juntamente com o sidekiq não está extrapolando o limite de conexões no banco, e, portanto, não faz sentido alterar.