>> Invalid program: every line marked with ERROR has a syntax error.
>> The parser stops at the first one until it has error recovery.

counter : global integer = 0;
total : integer = ;                         >> ERROR: missing value

define function add(a : integer, b : integer): integer
    return a + ;                            >> ERROR: missing operand
end function;

define procedure main():
    x : integer = (1 + 2;                   >> ERROR: missing ')'
    y : = 5;                                >> ERROR: missing type
    a + b;                                  >> ERROR: not a statement
    call add(1, 2);                         >> ERROR: missing 'with args'

    if x > 0                                >> ERROR: missing 'then'
        x = 1;
    end if;

    while x < 10 loop
        x++;
    end;                                    >> ERROR: missing 'loop'

    return;                                 >> ERROR: missing value or 'early'
end procedure;
