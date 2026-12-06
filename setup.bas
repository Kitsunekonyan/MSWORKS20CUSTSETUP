' ============================================================================
' Программа установки Microsoft Works 2.0 для MS-DOS (Русская версия)
' А. Лисицких
' bc /o /e /x setup.bas
' link setup.obj
' ============================================================================

DEFINT A-Z
DIM SHARED LastErr AS INTEGER

DECLARE SUB DrawScreen (Title$)
DECLARE SUB DrawBox (R1, C1, R2, C2, Fg, Bg, Shadow)
DECLARE SUB CenterText (Row, Text$, Fg, Bg)
DECLARE SUB VerifyDisk (DiskNum)
DECLARE SUB CopyDisk (DiskNum, Label$, Dest$)
DECLARE SUB UpdateSystem (Dest$)
DECLARE FUNCTION FileExists% (FileName$)

ON ERROR GOTO ErrHandler

Dest$ = "C:\WORKS"
Mode = 1 ' 1 = Полная (3 дискеты), 2 = Стандартная (2), 3 = Минимальная (1)

MainMenu:
DrawScreen "Установка Microsoft Works 2.0 для MS-DOS"
LOCATE 4, 3: COLOR 15, 1: PRINT "Добро пожаловать в программу установки Microsoft Works 2.0!"
LOCATE 5, 3: PRINT "Этот мастер скопирует файлы программы на ваш жесткий диск."

DrawBox 7, 3, 18, 78, 15, 1, 0
LOCATE 8, 5: COLOR 14, 1: PRINT "Выберите вариант установки (нажмите 1-3, стрелки или Enter):"

DO
    IF Mode = 1 THEN COLOR 0, 7 ELSE COLOR 15, 1
    LOCATE 10, 5: PRINT " [1] Полная установка      (Программа + Словари + Уроки)   [3 дискеты] "
    IF Mode = 2 THEN COLOR 0, 7 ELSE COLOR 15, 1
    LOCATE 11, 5: PRINT " [2] Стандартная установка (Программа + Словари/Драйверы)  [2 дискеты] "
    IF Mode = 3 THEN COLOR 0, 7 ELSE COLOR 15, 1
    LOCATE 12, 5: PRINT " [3] Минимальная установка (Только ядро и справка)         [1 дискета] "

    COLOR 15, 1
    LOCATE 14, 5: PRINT "Каталог установки: ";
    COLOR 14, 1: PRINT Dest$; SPACE$(45 - LEN(Dest$))
    LOCATE 16, 5: COLOR 7, 1: PRINT "(Нажмите C чтобы изменить каталог, ESC для выхода из установки)"

    K$ = ""
    WHILE K$ = "": K$ = INKEY$: WEND

    SELECT CASE K$
        CASE "1": Mode = 1
        CASE "2": Mode = 2
        CASE "3": Mode = 3
        CASE CHR$(0) + "H" ' Стрелка вверх
            Mode = Mode - 1: IF Mode < 1 THEN Mode = 3
        CASE CHR$(0) + "P" ' Стрелка вниз
            Mode = Mode + 1: IF Mode > 3 THEN Mode = 1
        CASE "C", "c", "С", "с"
            DrawBox 11, 14, 15, 66, 15, 3, 1
            LOCATE 12, 17: COLOR 15, 3: PRINT "Введите путь для установки:"
            LOCATE 13, 17: COLOR 14, 1: PRINT SPACE$(45)
            LOCATE 13, 18: INPUT "", NewDest$
            NewDest$ = UCASE$(LTRIM$(RTRIM$(NewDest$)))
            IF NewDest$ <> "" THEN
                IF RIGHT$(NewDest$, 1) = "\" AND LEN(NewDest$) > 3 THEN
                    NewDest$ = LEFT$(NewDest$, LEN(NewDest$) - 1)
                END IF
                Dest$ = NewDest$
            END IF
            GOTO MainMenu
        CASE CHR$(13) ' Enter
            EXIT DO
        CASE CHR$(27) ' ESC
            GOTO AbortSetup
    END SELECT
LOOP

' Создание целевого каталога
MKDIR Dest$

' Копирование Дискеты 1
CopyDisk 1, "ДИСКЕТУ N1 (Программа и Справка)", Dest$
SHELL "DEL " + Dest$ + "\SETUP.* >NUL"
SHELL "DEL " + Dest$ + "\DISK1.ID >NUL"

' Копирование Дискеты 2
IF Mode <= 2 THEN
    CopyDisk 2, "ДИСКЕТУ N2 (Словари, Драйверы и Шрифты)", Dest$
    SHELL "DEL " + Dest$ + "\DISK2.ID >NUL"
END IF

' Копирование Дискеты 3
IF Mode = 1 THEN
    CopyDisk 3, "ДИСКЕТУ N3 (Интерактивный самоучитель)", Dest$
    SHELL "DEL " + Dest$ + "\DISK3.ID >NUL"
END IF

' Вопрос об обновлении AUTOEXEC.BAT и CONFIG.SYS
DrawScreen "Установка Microsoft Works 2.0 - Настройка системы"
DrawBox 8, 5, 16, 76, 15, 1, 0
LOCATE 10, 8: COLOR 15, 1: PRINT "Рекомендуется обновить системные файлы:"
LOCATE 11, 10: PRINT "- Добавить "; Dest$; " в PATH (файл C:\AUTOEXEC.BAT)"
LOCATE 12, 10: PRINT "- Установить FILES=20 и BUFFERS=15 (файл C:\CONFIG.SYS)"
LOCATE 14, 8: COLOR 14, 1: PRINT "Выполнить автоматическую настройку? (Y/N): "

DO
    K$ = UCASE$(INKEY$)
    IF K$ = "Y" OR K$ = "Д" THEN
        UpdateSystem Dest$
        EXIT DO
    ELSEIF K$ = "N" OR K$ = "Н" OR K$ = CHR$(27) THEN
        EXIT DO
    END IF
LOOP

' Финальный экран
DrawScreen "Установка Microsoft Works 2.0 завершена"
DrawBox 8, 8, 16, 72, 15, 3, 1
CenterText 10, "Установка Microsoft Works 2.0 успешно завершена!", 15, 3
CenterText 12, "Каталог программы: " + Dest$, 14, 3
CenterText 13, "Для запуска русской версии введите: RWORKS", 15, 3
CenterText 15, "Нажмите любую клавишу для выхода в MS-DOS...", 7, 3
DO: LOOP WHILE INKEY$ = ""

COLOR 7, 0: CLS
END

AbortSetup:
COLOR 7, 0: CLS
PRINT "Установка Microsoft Works 2.0 прервана пользователем."
END

ErrHandler:
LastErr = ERR
RESUME NEXT

' ============================================================================
' Подпрограммы интерфейса, проверки и копирования
' ============================================================================

SUB CenterText (Row, Text$, Fg, Bg)
    COLOR Fg, Bg
    Col = 40 - (LEN(Text$) \ 2)
    IF Col < 1 THEN Col = 1
    LOCATE Row, Col: PRINT Text$;
END SUB

SUB CopyDisk (DiskNum, Label$, Dest$)
    IdFile$ = "A:\DISK" + LTRIM$(STR$(DiskNum)) + ".ID"

    DO WHILE NOT FileExists%(IdFile$)
        DrawScreen "Установка Microsoft Works 2.0 для MS-DOS"
        DrawBox 9, 6, 15, 74, 15, 4, 1
        CenterText 11, "Вставьте " + Label$ + " в дисковод A:", 15, 4
        CenterText 13, "Нажмите ENTER для продолжения (или ESC для выхода)...", 14, 4
        DO
            K$ = INKEY$
            IF K$ = CHR$(27) THEN COLOR 7, 0: CLS: END
        LOOP UNTIL K$ = CHR$(13)
    LOOP

    VerifyDisk DiskNum

    DrawScreen "Установка Microsoft Works 2.0 для MS-DOS"
    DrawBox 9, 6, 16, 74, 15, 1, 0
    CenterText 11, "Копирование файлов: " + Label$, 15, 1
    CenterText 12, "Целевой каталог: " + Dest$, 7, 1

    ' Отрисовка рамки прогресс-бара
    LOCATE 14, 15: COLOR 15, 1: PRINT "["; SPACE$(48); "]"
    FOR i = 1 TO 16
        LOCATE 14, 15 + i: COLOR 14, 1: PRINT CHR$(219);
        SOUND 32767, .3
    NEXT i

	SHELL "COPY A:\*.* " + Dest$ + "\*.* >NUL"

    FOR i = 17 TO 48
        LOCATE 14, 15 + i: COLOR 14, 1: PRINT CHR$(219);
        SOUND 32767, .2
    NEXT i
END SUB

SUB DrawBox (R1, C1, R2, C2, Fg, Bg, Shadow)
    W = C2 - C1 - 1
    IF Shadow = 1 THEN
        COLOR 8, 0
        FOR r = R1 + 1 TO R2 + 1
            LOCATE r, C1 + 2: PRINT STRING$(C2 - C1 + 1, 176);
        NEXT r
    END IF

    COLOR Fg, Bg
    LOCATE R1, C1: PRINT CHR$(201); STRING$(W, 205); CHR$(187);
    FOR r = R1 + 1 TO R2 - 1
        LOCATE r, C1: PRINT CHR$(186); SPACE$(W); CHR$(186);
    NEXT r
    LOCATE R2, C1: PRINT CHR$(200); STRING$(W, 205); CHR$(188);
END SUB

SUB DrawScreen (Title$)
    COLOR 15, 1
    CLS
    LOCATE 1, 2: PRINT Title$;
    LOCATE 2, 1: PRINT STRING$(80, 205);
    COLOR 0, 7
    LOCATE 25, 1: PRINT LEFT$("  ENTER=Продолжить   СТРЕЛКИ/1-3=Выбор   C=Каталог   ESC=Выход" + SPACE$(80), 80);
    COLOR 15, 1
END SUB

FUNCTION FileExists% (FileName$)
    LastErr = 0
    f = FREEFILE
    OPEN FileName$ FOR INPUT AS #f
    IF LastErr = 0 THEN
        CLOSE #f
        FileExists% = -1
    ELSE
        FileExists% = 0
    END IF
END FUNCTION

SUB UpdateSystem (Dest$)
    IF FileExists%("C:\AUTOEXEC.BAT") THEN
        SHELL "COPY C:\AUTOEXEC.BAT C:\AUTOEXEC.BAK >NUL"
        f = FREEFILE
        OPEN "C:\AUTOEXEC.BAT" FOR APPEND AS #f
        PRINT #f, ""
        PRINT #f, "SET PATH=%PATH%;" + Dest$
        CLOSE #f
    ELSE
        f = FREEFILE
        OPEN "C:\AUTOEXEC.BAT" FOR OUTPUT AS #f
        PRINT #f, "@ECHO OFF"
        PRINT #f, "SET PATH=" + Dest$
        CLOSE #f
    END IF

    IF FileExists%("C:\CONFIG.SYS") THEN
        SHELL "COPY C:\CONFIG.SYS C:\CONFIG.BAK >NUL"
        f = FREEFILE
        OPEN "C:\CONFIG.SYS" FOR APPEND AS #f
        PRINT #f, ""
        PRINT #f, "FILES=20"
        PRINT #f, "BUFFERS=15"
        CLOSE #f
    ELSE
        f = FREEFILE
        OPEN "C:\CONFIG.SYS" FOR OUTPUT AS #f
        PRINT #f, "FILES=20"
        PRINT #f, "BUFFERS=15"
        CLOSE #f
    END IF
END SUB

SUB VerifyDisk (DiskNum)
    DrawScreen "Установка Microsoft Works 2.0 для MS-DOS"
    DrawBox 9, 8, 15, 72, 15, 1, 0
    CenterText 11, "Проверка целостности файлов на Дискете N" + LTRIM$(STR$(DiskNum)) + "...", 14, 1
    CenterText 13, "Пожалуйста, подождите...", 7, 1

    SELECT CASE DiskNum
        CASE 1: CheckList$ = "WORKS.EXE|WPS.EXE|WORKS.HLP|WORKS.OVL|HELP.OVL|SPELL.OVL|THESAUR.OVL|RWORKS.COM|SCREEN.VID|INTL.RSC|COMM.SCD|COUNTRY.WPS|FINANCE.WKS|"
        CASE 2: CheckList$ = "THESAUR.LEX|MAIN.DIC|SPELLHLP.ID|THESAUR.ID|TTY.PRD|EPSONFX.PRD|HPDJ.PRD|"
        CASE 3: CheckList$ = "LEARN.EXE|LEARNONE.ID|LEARNTWO.ID|LEARNTHR.ID|WORKSONE.CTX|WORKSONE.SCN|WORKSONE.SOB|WORKSTWO.CTX|WORKSTHR.CTX|"
    END SELECT

    BadFile$ = ""
    PosStart = 1
    DO
        PosEnd = INSTR(PosStart, CheckList$, "|")
        IF PosEnd = 0 THEN EXIT DO
        Item$ = MID$(CheckList$, PosStart, PosEnd - PosStart)
        FullPath$ = "A:\" + Item$

        LastErr = 0
        f = FREEFILE
        OPEN FullPath$ FOR BINARY AS #f
        IF LastErr <> 0 OR LOF(f) = 0 THEN
            BadFile$ = Item$
            IF LastErr = 0 THEN CLOSE #f
            EXIT DO
        END IF

        ' Пробное чтение первого и последнего секторов файла с дискеты
        Buf$ = SPACE$(512)
        GET #f, 1, Buf$
        IF LOF(f) > 512 THEN GET #f, LOF(f) - 511, Buf$
        CLOSE #f

        IF LastErr <> 0 THEN
            BadFile$ = Item$
            EXIT DO
        END IF

        PosStart = PosEnd + 1
    LOOP

    IF BadFile$ <> "" THEN
        DrawScreen "Ошибка проверки носителя - Microsoft Works 2.0"
        DrawBox 8, 8, 16, 72, 15, 4, 1
        CenterText 10, "ОШИБКА: Файл " + BadFile$ + " отсутствует или поврежден!", 15, 4
        CenterText 12, "Проверьте дискету N" + LTRIM$(STR$(DiskNum)) + " на наличие сбойных секторов.", 14, 4
        CenterText 14, "Нажмите ESC для выхода из программы установки...", 15, 4
        DO: LOOP UNTIL INKEY$ = CHR$(27)
        COLOR 7, 0: CLS
        END
	END IF
END SUB