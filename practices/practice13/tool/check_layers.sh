#!/usr/bin/env bash

violations=$(
  grep -rlF 'package:http' lib/ | grep -vE '^lib/core/api/|_repository\.dart$'
  grep -rlF 'package:flutter/material' lib/ | grep -E '^lib/core/api/|_(model|repository)\.dart$'
)

if [[ -n "$violations" ]]; then
  printf '%s\n' "$violations"
  exit 1
fi

#Первая проверка находит файлы с package:http и исключает разрешённые пути.
#Вторая ищет material.dart там, где ему быть нельзя — в моделях, репозиториях и core/api.
#Если есть нарушение, скрипт выводит путь к файлу. Пустой вывод означает, что обе проверки прошли.