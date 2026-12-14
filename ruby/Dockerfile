FROM ruby:3.3-alpine
WORKDIR /app
COPY ruby/Gemfile ./Gemfile
RUN bundle install
COPY ruby/app.rb ./app.rb
EXPOSE 4567
CMD ["bundle","exec","ruby","app.rb","-o","0.0.0.0"]