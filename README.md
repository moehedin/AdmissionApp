# Приемная комиссия вуза — БД + интерфейсы

## Состав
- `01_schema.sql` — схема БД (4НФ)
- `02_package_spec.sql` — спецификация пакета
- `03_package_body.sql` — тело пакета
- `04_tests.sql` — тесты PL/SQL
- `csharp/` — WinForms приложение (Visual Studio, .NET 6+, NuGet: Oracle.ManagedDataAccess.Core)

## Запуск
1. Выполнить SQL-файлы в Oracle
2. Открыть csharp/ в Visual Studio, установить NuGet, указать строку подключения в DbHelper.cs
3. Запустить, выбрать интерфейс
