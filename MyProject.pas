Program Manager;
uses Crt, System;
var
  filePath, sss: string;
  stata: boolean;
  MenuPos, i: integer;
  NumTask, JobTask: LongInt;
  key: char;
  
const config = 'D:\project\config.txt';

//резервное сохранение файла с настройками
procedure WriteConfig(puth: string; status: boolean; job:integer; num: integer);
var
  filee: TextFile;
begin
  Assign(filee, config);
  Rewrite(filee);
  Writeln(filee, puth);
  if status then Writeln(filee,1)
  else Writeln(filee,0);
  Writeln(filee,job);
  Writeln(filee,num);
  Close(filee);
end;

//Прогон файла и переформатирование его в нужный нам вид (при запуске программы и если мы открываем другой файл)
procedure Look(flag: boolean);
var
  filee, dinamic: TextFile;
  s: string;
  num, job, i: integer;
begin
  if filePath = '' then Exit;
  if not FileExists(filePath) then Exit;
  num := 0;
  job := 0;
  Assign(filee, filePath);
  Assign(dinamic, 'c.txt');
  var enc := System.Text.Encoding.GetEncoding(1251);
  Reset(filee);
  Rewrite(dinamic);
  while not EOF(filee) do
  begin
    ReadLn(filee, s);
    if s = '' then Continue;
    num := num + 1;
    if Length(s) > 3 then
    begin
      if (Copy(s, 1, 3) <> '[ ]') and (Copy(s, 1, 3) <> '[X]') then  s := '[ ] ' + s
      else if s[2] = 'X' then job := job + 1;
    end
    else
      s := '[ ] ' + s;
    if s[Length(s)-2] <> '-' then s := s + ' - 0'
    else
    begin
      if not(s[Length(s)] in ['0'..'5']) then
      begin
        Delete(s, Length(s), 1);
        s := s + '0';
      end;
    end;
    Writeln(dinamic, s);
  end;
  Close(filee);
  Close(dinamic);
  Assign(filee, filePath);
  Assign(dinamic, 'c.txt');
  Erase(filee);
  Rename(dinamic, filePath);
  NumTask := num;
  JobTask := job;
  WriteConfig(filePath, stata, JobTask, NumTask);
  if flag then
  begin
    ClrScr;
    Writeln('Привёл новый файл в вид [< /X>] <Задание> - <Важность>, чтобы точно не было проблем с работой приложения');
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
  end;
end;

//проверка пути к файлу
function ValidPath: boolean;
begin
  ValidPath:= false;
  if filePath = '' then
  begin
    ClrScr;
    Writeln('Файл не выбран');
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
  if not FileExists(filePath) then
  begin
    ClrScr;
    Writeln('Что-то случилось с путём к файлу, попробуйте ещё раз подсоединить путь в настройках файла');
    filePath := '';
    NumTask := 0;
    JobTask := 0;
    WriteConfig(filePath, stata, JobTask,NumTask);
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
  ValidPath:= True;
end;

//Считывание прошлых настроек, сохраненных при прошлом входе
procedure ReadConfig;
  var
    filee: TextFile;
    s: string;
    code: integer;
  begin
    if not FileExists(config) then 
    begin 
      Close(filee);
      WriteConfig('', false, 0, 0);
      Exit;
    end;
    Assign(filee, config);
    Reset(filee);
    ReadLn(filee, filePath);
    if not FileExists(filePath) then 
    begin 
      Close(filee);
      WriteConfig('', false, 0, 0);
      Exit;
    end;
    ReadLn(filee, s);
    if s = '1' then stata := True
    else
    begin
      if s = '0' then stata := False
      else  
      begin 
        Close(filee);
        WriteConfig('', false, 0, 0);
        Exit;
      end;
    end;
    ReadLn(filee, s);
    Val(s, JobTask, code);
    if code <> 0 then 
    begin 
      Close(filee);
      WriteConfig('', false, 0, 0);
      Exit;
    end;
    ReadLn(filee, s);
    Val(s, NumTask, code);
    if code <> 0 then 
    begin 
      Close(filee);
      WriteConfig('', false, 0, 0);
      Exit;
    end;
    Close(filee);
  end;

//Проверка существует ли папка
function CheckPath(path: string): integer;
begin
  if path = '' then CheckPath := 0
  else
  begin
    if path[Length(path)] <> '\' then path := path + '\';
    if System.IO.Directory.Exists(path) then CheckPath := 1
    else CheckPath := 2;
  end;
end;

//Проверка имени файла на запрещенные символы
function CheckName(name: string): integer;
var
  i: integer;
begin
  CheckName := 1;
  if name = '' then CheckName := 0;
  for i := 1 to Length(name) do
    if Pos(name[i], '\/:*?"<>|') > 0 then
      CheckName := 2;
end;

//считывание пути файла
procedure SelectFile;
var
  path, name: string;
  filee: TextFile;
begin
  ClrScr;
  TextColor(White);
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Введите путь к папке, где будет лежать/лежит файл: ');
  ReadLn(path);
  while CheckPath(path) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln();
    TextColor(Red);
    Writeln('!Папка не найдена, проверьте корректность ввода и попробуйте ещё раз'); 
    TextColor(White);
    Write('Введите путь к папке, где будет лежать/лежит файл: '); 
    ReadLn(path);
  end;
  if CheckPath(path) = 0 then Exit;
  ClrScr;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  TextColor(White);
  Write('Путь к папке: ', path); 
  Writeln();
  Write('Введите название файла (если такого не существует, то создаться новый файл): ');
  ReadLn(name);
  while CheckName(name) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln();
    TextColor(Red);
    Writeln('!Название файла не должно содержать символы \/:*?"<>|'); 
    TextColor(White);
    Write('Путь к папке: ', path); 
    Writeln();
    Write('Введите название файла (если такого не существует, то создаться новый файл): ');
    ReadLn(name);
  end;
  if CheckName(name) = 0 then Exit;
  if Pos('.', name) = 0 then
    name := name + '.txt';
  if path[Length(path)] <> '\' then
    path := path + '\';
  path := path + name;
  ClrScr;
  if FileExists(path) then
  begin
    filePath := path;
    Look(True);
    Exit;
  end
  else
  begin
    Assign(filee, path);
    Rewrite(filee);
    Close(filee);
    filePath := path;
    JobTask := 0;
    NumTask := 0;
    WriteConfig(filePath, stata, JobTask,NumTask);
    Writeln('Новый файл создан: ', filePath);
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
end;

//Удаляем файл
procedure DeletFile1;
var
  filee: TextFile;
  flag: char;
begin
  if not ValidPath then Exit;
  ClrScr;
  Writeln('Файл: ', filePath);
  Writeln('ВНИМАНИЕ! Удаление нельзя отменить!');
  Write('Удалить файл? [y/n]: ');
  ReadLn(flag);
  if (flag = 'y') or (flag = 'Y') then
  begin
    if DeleteFile(filePath) then
    begin
      filePath := '';
      JobTask := 0;
      NumTask := 0;
      WriteConfig(filePath, stata, JobTask,NumTask);
      Writeln('Файл удалён');
    end
    else Writeln('Ошибка удаления');
  end
  else Writeln('Удаление отменено');
  Writeln('Для продолжения нажмите Enter');
  ReadLn();
end;

//Менюшка работы с файлом
procedure FileMenu;
var
  localPos, clock: integer;
  key: char;
begin
  localPos := 0;
  while True do
  begin
    ClrScr;
    TextColor(White);
    Writeln('НАСТРОЙКИ ФАЙЛА');
    Writeln();
    Writeln('Для перемещения по меню используйте стрелки вверх/вниз');
    Writeln('Для выбора пункта нажмите Enter');
    Writeln();
    clock := 2;
    if filePath <> '' then 
    begin
      Writeln('Текущий файл: ', filePath);
      clock:= 3;
    end
    else Writeln('Файл не выбран');
    Writeln();
    if filePath = '' then
    begin
      if localPos = 0 then TextColor(Cyan) else TextColor(White);
      Writeln('1. Выбрать/cоздать файл');      
      if localPos = 1 then TextColor(Cyan) else TextColor(White);
      Writeln('2. Назад');
    end
    else
    begin
      if localPos = 0 then TextColor(Cyan) else TextColor(White);
      Writeln('1. Выбрать/cоздать другой файл');
      if localPos = 1 then TextColor(Cyan) else TextColor(White);
      Writeln('2. Удалить текущий файл');
      if localPos = 2 then TextColor(Cyan) else TextColor(White);
      Writeln('3. Назад');
    end;
    key := ReadKey;
    if key = #38 then 
     begin
       LocalPos := LocalPos - 1;
       if LocalPos < 0 then LocalPos := clock;
     end;
    if key = #40 then
    begin
      LocalPos := LocalPos + 1;
      if LocalPos > clock then LocalPos := 0;
    end;
    if key = #13 then
    begin
      if LocalPos = 0 then SelectFile
      else
      begin
        if LocalPos = (clock -1) then Exit;
        DeletFile1;
      end;
    end;
  end;
end;

//Вывод списка
procedure WriteTask;
var 
  i, o, Importance, code: integer;
  filee: TextFile;
  str: string;
begin
  if not ValidPath then Exit;
  if NumTask = 0 then
  begin
    Writeln('    Список задач пока пуст');
    Exit;
  end;
  Assign(filee, filePath);
  Reset(filee);
  TextColor(Cyan);
  Write('[X] - задание выполнено, ');
  TextColor(LightCyan);
  Writeln('[ ] - задание не выполнено, ');
  for i := 1 to NumTask do
  begin
    ReadLn(filee, str);
    if str[2] = 'X' then TextColor(Cyan)
    else TextColor(LightCyan);
    Val(str[Length(str)], Importance, code);
    Write('    ');
    for o := 1 to Length(str)-1 do
    begin
      Write(str[o]);
      if o = 3 then Write(' '+ i+'.');
    end;
    Write('  ');
    TextColor(Yellow);
    for o := 1 to Importance do
      Write('★');
    for o := Importance+1 to 5 do
      Write('☆');
    TextColor(White);
    Writeln();
  end;
  Close(filee);
end;

//Меню просто списка
procedure MenuWriteTask;
begin
  ClrScr;
  if filePath = '' then Writeln('Сначала выберите файл в "Настройках файла"')
  else 
  begin 
    if not ValidPath then Exit;
    TextColor(White);
    Writeln('Путь к выбранному файлу: ', filePath);
    if (stata) and (NumTask <> 1) then Writeln('У вас выполнено ', JobTask, ' из ',  NumTask, ' задач');
    if (stata) and (NumTask = 1) then Writeln('У вас выполнено ', JobTask, ' из ',  NumTask, ' задачи');
    Writeln();
    WriteTask;
  end;
  Writeln();
  Writeln('Нажмите Enter, чтобы продолжить..');
  ReadLn();
end;

//считывание числа с диапозона
function CheckNum(lt: integer; rt: integer; s:string): integer;
var
  num, error: integer;
begin
  if s = '' then CheckNum := 0
  else
  begin
    Val(s, num, error);
    if error <> 0 then CheckNum := 2
    else 
    begin
      if (num < lt) or (num >rt) then CheckNum := 2
      else CheckNum := 1;
    end;
  end;
end;

//добавление эллемента 
procedure AddTask;
var
  filee: TextFile;
  s, str, s1: string;
  index, code, i: integer;
  tempTasks: array of string;
begin
  SetLength(tempTasks, NumTask + 1);
  if not ValidPath then Exit;
  str := '[ ]';
  ClrScr;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Введите номер строки от 1 до ', NumTask + 1,', куда добавить задачу: ');
  ReadLn(s);
  While CheckNum(1, NumTask+1, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln();
    Write('Введите номер строки от 1 до ', NumTask + 1,', куда добавить задачу: ');
    ReadLn(s);
  end;
  if CheckNum(1, NumTask+1, s) = 0 then Exit;
  Val(s, index, code);
  ClrScr;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Writeln('Новая задача будет добавлена в ', index,' строку по счету');
  Write('Введите новую задачу: ');
  ReadLn(s);
  if s = '' then Exit;
  ClrScr;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Writeln('Новая задача будет добавлена в ', index,' строку по счету');
  Writeln('Новая задача: ', s);
  str := str +' '+ s + ' - ';
  s1 := s;
  Write('Введите важность новой задачи (от 0 до 5): ');
  ReadLn(s);
  While CheckNum(0, 5, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln();
    Writeln('Новая задача будет добавлена в ', index,' строку по счету');
    Writeln('Новая задача: ', s1);
    Write('Введите важность новой задачи (от 0 до 5): ');
    ReadLn(s);
  end;
  if CheckNum(0, 5, s) = 0 then Exit;
  str := str + s;
  Assign(filee, filePath);
  Reset(filee);
  for i := 1 to NumTask do
    ReadLn(filee, tempTasks[i]);
  Close(filee);
  Assign(filee, filePath);
  Rewrite(filee);
  if NumTask < index then 
  begin
    for i := 1 to NumTask do
      WriteLn(filee, tempTasks[i]);
    Writeln(filee, str);
  end
  else
  begin
      for i := 1 to index-1 do
        WriteLn(filee, tempTasks[i]);
      Writeln(filee, str);
      for i := index to NumTask do
        WriteLn(filee, tempTasks[i]);
  end;
  Close(filee);
  ClrScr;
  Writeln('Новая задача добавлена!');
  NumTask := NumTask + 1;
  WriteConfig(filePath, stata, JobTask,NumTask);
  Writeln('Нажмите Enter, чтобы продолжить..');
  ReadLn();
end;

//удаление эллемента 
procedure DelTask;
var
  filee: TextFile;
  s: string;
  index, code, i: integer;
  tempTasks: array of string;
begin
  ClrScr;
  if not ValidPath then Exit;
  SetLength(tempTasks, NumTask + 1);
  if NumTask = 0 then
  begin
    Writeln('Список задач пуст');
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Введите номер, от 1 до ', NumTask,', задачи, которую хотите удалить: ');
  ReadLn(s);
  While CheckNum(1, NumTask, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln();
    Write('Введите номер, от 1 до ', NumTask,', задачи, которую хотите удалить: ');
    ReadLn(s);
  end;
  if CheckNum(1, NumTask, s) = 0 then Exit;
  Val(s, index, code);
  ClrScr;
  Write('Уверены ли, что хотите уделить строку под номером ', index,'? [y/n] ');
  ReadLn(s);
  if (s <> 'Y') and  (s <> 'y') then Exit;
  Assign(filee, filePath);
  Reset(filee);
  for i := 1 to NumTask do
    ReadLn(filee, tempTasks[i]);
  Close(filee);
  Assign(filee, filePath);
  Rewrite(filee);
  for i := 1 to index - 1 do
    WriteLn(filee, tempTasks[i]);
  for i := index + 1 to NumTask do
  begin
    WriteLn(filee, tempTasks[i]);
  end;
  if tempTasks[index][2] = 'X' then JobTask := JobTask - 1;
  Close(filee);
  ClrScr;
  Writeln('Задача под номером ', index,' удалена!');
  NumTask := NumTask - 1;
  WriteConfig(filePath, stata, JobTask,NumTask);
  Writeln('Нажмите Enter, чтобы продолжить..');
  ReadLn();
end;

//изменение статуса задачи
procedure TaskStata;
var
  filee: TextFile;
  s: string;
  index, code, i: integer;
  tempTasks: array of string;
begin
  if not ValidPath then Exit;
  SetLength(tempTasks, NumTask + 1);
  ClrScr;
  if NumTask = 0 then
  begin
    Writeln('Список задач пуст');
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Введите номер задачи, от 1 до ', NumTask,' ,для смены статуса: ');
  ReadLn(s);
  While CheckNum(1, NumTask, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln();
    Write('Введите номер задачи, от 1 до ', NumTask,' ,для смены статуса: ');
    ReadLn(s);
  end;
  if CheckNum(1, NumTask, s) = 0 then Exit;
  Val(s, index, code);
  
  Assign(filee, filePath);
  Reset(filee);
  for i := 1 to NumTask do
    ReadLn(filee, tempTasks[i]);
  Close(filee);
  if tempTasks[index][2] = ' ' then
  begin
    tempTasks[index][2] := 'X';
    JobTask := JobTask + 1;
  end
  else
  begin
    tempTasks[index][2] := ' '; 
    JobTask := JobTask - 1;
  end;
  Assign(filee, filePath);
  Rewrite(filee);
  for i := 1 to NumTask do
    WriteLn(filee, tempTasks[i]);
  Close(filee);
  ClrScr;
  WriteConfig(filePath, stata, JobTask,NumTask);
  Writeln('Я изменил статус задачи');
  Writeln('Нажмите Enter, чтобы продолжить');
  ReadLn;
end;

//Изменение задачи
procedure EditTitle;
var
  filee: TextFile;
  s: string;
  index, code, i, pos1, pos2: integer;
  tempTasks: array of string;
begin
  
  if not ValidPath then Exit;
  SetLength(tempTasks, NumTask + 1);
  ClrScr;
  if NumTask = 0 then
  begin
    TextColor(Red);
    Writeln('Список задач пуст');
    TextColor(White);
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn;
    Exit;
  end;  
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln;
  Write('Введите номер задачи для изменения (от 1 до ', NumTask, '): ');
  ReadLn(s);
  while CheckNum(1, NumTask, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln;
    Write('Введите номер задачи для изменения от 1 до ', NumTask, ': ');
    ReadLn(s);
  end;
  if CheckNum(1, NumTask, s) = 0 then Exit;
  Val(s, index, code);
  Assign(filee, filePath);
  Reset(filee);
  for i := 1 to NumTask do
    ReadLn(filee, tempTasks[i]);
  Close(filee);
  ClrScr;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Текущая задача: ');
  Writeln(tempTasks[index]);
  Write('Введите новую задачу: ');
  ReadLn(s);
  if s = '' then Exit;
  pos1 := 3;
  pos2 := Length(tempTasks[index]) - 2; 
  
  if (pos1 > 0) and (pos2 > 0) then
  begin
    Delete(tempTasks[index], pos1 + 2, pos2 - pos1 - 2);
    Insert(s, tempTasks[index], pos1 + 2);
  end;
  Assign(filee, filePath);
  Rewrite(filee);
  for i := 1 to NumTask do
    WriteLn(filee, tempTasks[i]);
  Close(filee);
  ClrScr;
  Writeln('Задача успешно изменена!');
  Writeln('Нажмите Enter, чтобы продолжить');
  ReadLn;
end;

//Изменяем важность
procedure EditImportance;
var
  filee: TextFile;
  s: string;
  index, code, i, newImportance: integer;
  tempTasks: array of string;
begin
  if not ValidPath then Exit;
  SetLength(tempTasks, NumTask + 1);
  ClrScr;
  if NumTask = 0 then
  begin
    Writeln('Список задач пуст');
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Введите номер задачи для изменения важности (от 1 до ', NumTask, '): ');
  ReadLn(s);
  
  while CheckNum(1, NumTask, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln;
    Write('Введите номер задачи для изменения важности от 1 до ', NumTask, ': ');
    ReadLn(s);
  end;
  if CheckNum(1, NumTask, s) = 0 then Exit;
  Val(s, index, code);
  Assign(filee, filePath);
  Reset(filee);
  for i := 1 to NumTask do
    ReadLn(filee, tempTasks[i]);
  Close(filee);
  ClrScr;
  Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
  Writeln();
  Write('Введите важность задачи от 0 до 5: ');
  ReadLn(s);
  while CheckNum(0, 5, s) = 2 do
  begin
    ClrScr;
    Writeln('Для выхода не пишите никакие знаки, нажмите только Enter');
    Writeln;
    Write('Введите важность задачи от 0 до 5: ');
    ReadLn(s);
  end;
  if CheckNum(0, 5, s) = 0 then Exit;
  Val(s, newImportance, code);
  tempTasks[index][Length(tempTasks[index])] := Chr(Ord('0') + newImportance);
  Assign(filee, filePath);
  Rewrite(filee);
  for i := 1 to NumTask do
    WriteLn(filee, tempTasks[i]);
  Close(filee);
  ClrScr;
  Writeln('Важность задачи изменена!');
  Writeln('Нажмите Enter, чтобы продолжить');
  ReadLn;
end;

//очистка файлика
procedure ClearTasks;
var
  filee: TextFile;
  s: char;
begin
  ClrScr;
  if not ValidPath then Exit;
  if NumTask = 0 then
  begin
    Writeln('Список задач уже пуст');
    Writeln('Нажмите Enter, чтобы продолжить');
    ReadLn();
    Exit;
  end;
  Writeln('!Это действие НЕЛЬЗЯ отменить!');
  Writeln('Все задачи будут удалены навсегда');
  Writeln();
  Write('Вы уверены? (y/n): ');
  ReadLn(s);
  if (s = 'y') or (s = 'Y') then
  begin
    Assign(filee, filePath);
    Rewrite(filee);
    Close(filee);
    NumTask := 0;
    JobTask := 0;
    WriteConfig(filePath, stata, JobTask,NumTask);
    ClrScr;
    Writeln('Список задач полностью очищен!');
    TextColor(White);
  end
  else
  begin
    ClrScr;
    Writeln('Очистка отменена');
  end;
  Writeln('Нажмите Enter, чтобы продолжить');
  ReadLn();
end;

//сортировочка
procedure Sorted;
var
  tempTasks: array of string;
  NumTasks: array of integer;
  filee: TextFile;
  i, j, code: integer;
begin
  if not ValidPath then Exit;
  SetLength(tempTasks, NumTask + 1);
  SetLength(NumTasks, NumTask + 1);
  if filePath = '' then Exit;
  Assign(filee, filePath);
  Reset(filee);
  for i := 1 to NumTask do
  begin
    ReadLn(filee, tempTasks[i]);
    Val(tempTasks[i][Length(tempTasks[i])], NumTasks[i], code);
  end;
  Close(filee);
  Assign(filee, filePath);
  Rewrite(filee);
  for i := 5 downto 0 do
  begin
    for j := 1 to NumTask do
    begin
      if NumTasks[j] = i then WriteLn(filee, tempTasks[j]);
    end;
  end;
  Close(filee);
end;

//менюшка для редактирования списка
procedure MenuJobTask;
var
  localPos, i: integer;
  key: char;
  flag: boolean;
begin
  localPos := 0;
  flag := False;
  while True do
  begin
    ClrScr;
    if filePath = '' then
    begin
      Writeln('Файл не выбран');
      Writeln('Нажмите Enter, чтобы продолжить');
      ReadLn();
    end
    else 
    begin
      localPos := 0;
      while True do
      begin
        ClrScr;
        TextColor(White);
        Writeln('РАБОТА СО СПИСКОМ ЗАДАЧ');
        Writeln();
        Writeln('Для перемещения по меню используйте стрелки вверх/вниз');
        Writeln('Для выбора пункта нажмите Enter');
        Writeln();
        for i:= 0 to 8 do
        begin
          if i = localPos then TextColor(Cyan);
          case i of
            0: begin
              if flag then 
              begin
                Writeln('1. Скрыть список задач');
                TextColor(White);
                WriteTask;
              end
              else Writeln('1. Раскрыть список задач, чтобы было удобней работать');
              end;
            1: Writeln('2. Добавить новый пункт в список задач');
            2: Writeln('3. Удалить пункт из списка задач');
            3: Writeln('4. Изменить статус задачи (сделал/не сделал)');
            4: Writeln('5. Изменить задачу из списка');
            5: Writeln('6. Изменить важность задачи из списка');
            6: Writeln('7. Отсортировать список задач');
            7: Writeln('8. Очистить список');
            8: Writeln('9. Вернуться назад');
          end;
          TextColor(White);
        end;
        key := ReadKey;
        if key = #38 then 
        begin
          localPos := localPos - 1;
          if localPos < 0 then localPos := 8;
        end;
        if key = #40 then
        begin
          localPos := localPos + 1;
          if MenuPos > 8 then localPos := 0;
        end;
        if key = #13 then
        begin
          case localPos of
            0: flag := not flag;
            1: AddTask;
            2: DelTask;
            3: TaskStata;
            4: EditTitle;
            5: EditImportance;
            6: begin
               Sorted;
               ClrScr;
               if NumTask > 0 then Writeln('Cписок отсортирован')
               else Writeln('Список пустой, отсортировать нельзя');
               Writeln('Нажмите Enter, чтобы продолжить');
               ReadLn();
               end;
            7: ClearTasks;
            8: Exit;
          end;
        end;
      end;
    end;
  end;
end;

begin
  filePath := '';
  stata := false;
  JobTask := 0;
  NumTask := 0;
  ReadConfig;
  MenuPos := 0;
  Look(false);
  while True do
    begin
    ClrScr;
    TextColor(White);
    Writeln('ГЛАВНОЕ МЕНЮ');
    Writeln();
    Writeln('Привет дорогой пользователь, желаю продуктивной работы;)');
    Writeln('Для перемещения по меню используйте стрелки вверх/вниз');
    Writeln('Для выбора пункта нажмите Enter');
    Writeln();
    if filePath = '' then Writeln('Файл не выбран. Для работы выберите/создайте файл в "Настройках файла"')
    else 
    begin 
       Writeln('Путь к выбранному файлу: ', filePath);
       Writeln('Можете выбрать другой файл в "Настройках файла"');
       if (stata) and (NumTask <> 1) then Writeln('У вас выполнено ', JobTask, ' из ',  NumTask, ' задач');
       if (stata) and (NumTask = 1) then Writeln('У вас выполнено ', JobTask, ' из ',  NumTask, ' задачи');
    end;
    Writeln();
    for i:= 0 to 4 do
    begin
      if i = MenuPos then TextColor(Cyan);
      case i of
        0: Writeln('1. Настройки файла');
        1: Writeln('2. Просмотр списка задач');
        2: Writeln('3. Редактирование списка задач');
        3: begin
           Write('4. Показывать статистику: ');
           if stata then Writeln('Да') 
           else Writeln('Нет');
           end;
        4: Writeln('5. Выход');
      end;
      TextColor(White);
    end;
    key := ReadKey;
    if key = #38 then 
    begin
      MenuPos := MenuPos - 1;
      if MenuPos < 0 then MenuPos := 4;
    end;
    if key = #40 then
    begin
      MenuPos := MenuPos + 1;
      if MenuPos > 4 then MenuPos := 0;
    end;
    if key = #13 then
    begin
      case MenuPos of
        0: FileMenu;
        1: MenuWriteTask;
        2: MenuJobTask;
        3: begin
           stata := not stata;
           WriteConfig(filePath, stata, JobTask,NumTask);
           end;
        4: begin
          Write('Уверены, что хотите выйти?[y/n] ');
          ReadLn(sss);
          if (sss = 'y') or (sss = 'Y') then  Exit;
          end;
      end;
    end;
  end;
end.