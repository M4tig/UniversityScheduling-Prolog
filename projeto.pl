% Numero: 106507 -- Nome: Martim Afonso 
:-set_prolog_flag(answer_write_options,[max_depth(0)]). % para listas completas
:-["dados.pl"], ["keywords.pl"]. % 

/*---------------------------------------------------------------------------*/
/*--------------------------3.1-Qualidade de Dados---------------------------*/
/*---------------------------------------------------------------------------*/

/*eventosSemSala/1 eh um predicado que procura todos os eventos que nao tenham
uma sala designada(semSala) onde EventosSemSala eh uma lista, ordenada eh sem
elementos repetidos, de IDs de eventos sem sala*/

eventosSemSalas(EventosSemSala) :-
        findall(X, 
                (evento(X,_,_,_,semSala)), 
                EventosSemSala).

/*eventosSemSalasDiaSemana/2 eh um predicado que procura todos os eventos que
nao tenham uma sala designada(semSala) que ocorram num determinado dia da 
semana(DiaDaSemana)*/

eventosSemSalasDiaSemana(DiaDaSemana, Eventos) :-
        findall(X, 
                (evento(X,_,_,_,semSala), horario(X,DiaDaSemana,_,_,_,_)), 
                Eventos).

/*semestre/2 eh um predicado auxiliar onde ListaPeriodos eh uma lista de 
periodos eh adiciona os periodos equivalentes a semestres*/

semestre([], []).
semestre(ListaPeriodos, ListaPeriodosSem) :- 
        ((member((p1),ListaPeriodos);member((p2),ListaPeriodos)),
        append(ListaPeriodos, [p1_2], ListaPeriodosSem)).
semestre(ListaPeriodos, ListaPeriodosSem) :- 
        ((member((p3),ListaPeriodos);member((p4),ListaPeriodos)),
        append(ListaPeriodos, [p3_4], ListaPeriodosSem)).

/*eventosSemSalasPeriodo/2 eh um predicado que procura todos os eventos que nao
tenham uma sala designada(semSala) que ocorram num determinado periodo*/

eventosSemSalasPeriodo(ListaPeriodos, Eventos) :-
        semestre(ListaPeriodos, ListaPeriodosSem),
        findall(X, 
                (evento(X,_,_,_,semSala), member(Periodos, ListaPeriodosSem), 
                horario(X,_,_,_,_,Periodos)), 
                Eventos).

/*---------------------------------------------------------------------------*/
/*---------------------------3.2-Pesquisas Simples---------------------------*/
/*---------------------------------------------------------------------------*/

/*organizaEventosAux/3 eh um predicado auxiliar que recebe uma lista de IDs que 
identificam eventos(ListaEventos), uma determinada lista de 
periodos(ListaPeriodo) de modo a incluir as semestrais eh verifica se os eventos
ocorrem nesses Periodo*/

organizaEventosAux([],_,[]).
organizaEventosAux([H|T], ListaPeriodos, [H|R]) :-
        member(Periodo,ListaPeriodos),
        horario(H,_,_,_,_,Periodo),!,
        organizaEventosAux(T, ListaPeriodos, R).
organizaEventosAux([_|T], ListaPeriodos, R)  :-
        organizaEventosAux(T, ListaPeriodos, R).

/*organizaEventos/3 eh um predicado que recebe uma lista de IDs que identificam
eventos(ListaEventos), um determinado periodo(Periodo) eh devolve uma lista
ordenada eh sem elementos repetidos dos Ids dos eventos de ListaEventos que 
ocorrem no Periodo*/

organizaEventos(ListaEventos, Periodo, EventosNoPeriodo) :-
        semestre([Periodo],ListaPeriodos),!,
        organizaEventosAux(ListaEventos, ListaPeriodos, EventosNoPeriodoNaoOrd),
        sort(EventosNoPeriodoNaoOrd, EventosNoPeriodo).

/*eventosMenoresQue/2 eh um predicado que recebe um valor correspondente a
duracao de um evento(Duracao) eh devolve uma lista ordenada eh sem elementos
repetidos de eventos com duracao menor ou igual a Duracao*/

eventosMenoresQue(Duracao, ListaEventosMenoresQue) :- 
        findall(X,
                ((horario(X,_,_,_,Y,_)), Y =< Duracao),
                ListaEventosMenoresQue).

/*eventosMenoresQueBool/2 eh um predicado que eh verdadeiro caso o evento
identificado por ID tiver duracao menor ou igual a Duracao*/

eventosMenoresQueBool(ID, Duracao) :- 
        horario(ID,_,_,_,Y,_), Y =< Duracao.

/*procuraDisciplinas/2 eh um predicado que recebe um determinado curso(Curso) eh
devolve uma lista ordenada alfabeticamente do nome das disciplinas do
curso(Curso)*/

procuraDisciplinas(Curso, ListaDisciplinas) :- 
        findall(X,
                turno(X, Curso,_,_),
                ListaEventos),
        findall(Y,
                (evento(Evento,Y,_,_,_),member(Evento, ListaEventos)),
                ListaDisciplinasNaoOrd),
        sort(ListaDisciplinasNaoOrd, ListaDisciplinas).

/*periodoDisciplina/3 eh um predicado auxiliar que recebe um nome de uma
disciplina(NomeDisciplina), um curso(Curso) eh verifica se NomeDisciplina
pertence as disciplinas do curso eh se sim devolve o periodo(Periodo) no qual a 
mesma ocorre*/

periodoDisciplina(NomeDisciplina,Curso,Periodo) :-
        evento(ID1,NomeDisciplina,_,_,_),
        turno(ID2,Curso,_,_),
        ID1 == ID2,
        horario(ID1,_,_,_,_,Periodo).

/*organizaDisciplinasAux/4 eh um predicado auxiliar que recebe uma lista de
disciplinas(ListaDisciplinas) um curso(Curso) eh ao usar o predicado
periodoDisciplina/3 verifica o periodo de cada disciplina de ListaDisciplinas
eh consoante o semestre em que ocorrer assim o adiciona ou a Lista1 ou a 
Lista2*/

organizaDisciplinasAux([],_,[],[]).
organizaDisciplinasAux([P|R], Curso, [P|Resto], S2) :-
        periodoDisciplina(P, Curso, Periodo),
        member(Periodo,[p1,p2,p1_2]),!,
        organizaDisciplinasAux(R, Curso, Resto, S2).
organizaDisciplinasAux([P|R], Curso, S1,[P|Resto]) :-
        periodoDisciplina(P, Curso, Periodo),
        member(Periodo,[p3,p4,p3_4]),!,
        organizaDisciplinasAux(R, Curso, S1, Resto).

/*organizaDisciplinas/3 eh um predicado que recebe uma lista de 
disciplinas(ListaDisciplinas) um curso(Curso) eh ao usar o predicado auxiliar
organizaDisciplinasAux/4 devolve uma lista de duas listas uma com as disciplinas
que ocorrem no primeiro semestre eh a outra com as disciplinas que ocorrem no
segundo semestre(Semestres)*/

organizaDisciplinas(ListaDisciplinas, Curso, Semestres) :-
        organizaDisciplinasAux(ListaDisciplinas, Curso, Lista1, Lista2),
        Semestres = [Lista1, Lista2].

/*horasCurso/4 eh um predicado que recebe um periodo(Periodo), um curso(Curso),
um ano(Ano) eh devolve TotalHoras o numero de horas total eventos associados ao 
Curso, no determinado Ano eh Periodo*/

horasCurso(Periodo, Curso, Ano, TotalHoras) :-
        semestre([Periodo],ListaPeriodosSem),
        findall(ID,
                (turno(ID,Curso,Ano,_),member(Periodos,ListaPeriodosSem),
                horario(ID,_,_,_,_,Periodos)), 
                IDs),
        list_to_set(IDs,IdsUnicos),
        findall(Duracao,
                (member(ID,IdsUnicos), horario(ID, _, _, _, Duracao, _)), 
                Duracoes),
        sum_list(Duracoes, TotalHoras).

/*evolucaoHorasCurso/2 eh um predicado que recebe um curso(Curso) eh devolve uma 
lista de tuplos ordenada por Ano eh Periodo crescentes na forma 
(Ano, Periodo, TotalHoras) onde TotalHoras eh o numero total de horas do Curso 
obtidas pelo uso do predicado horasCurso/4*/

evolucaoHorasCurso(Curso, Evolucao) :-
        findall((Ano, Periodo, TotalHoras), 
                (member(Ano, [1, 2, 3]), member(Periodo, [p1, p2, p3, p4]), 
                horasCurso(Periodo, Curso, Ano, TotalHoras)), 
                Evolucao).

/*---------------------------------------------------------------------------*/
/*---------------------3.3-Ocupacoes criticas de salas-----------------------*/
/*---------------------------------------------------------------------------*/

/*ocupaSlot/5 eh um predicado que recebe que recebe uma determinada hora
inicial(HoraInicioDada), uma hora final(HoraFimDada), uma hora a que se inicia 
um evento(HoraInicioEvento) eh uma hora a que termina um evento(HoraFimEvento) 
eh devolve o numero de horas sobrepostas(Horas)*/

ocupaSlot(HoraInicioDada, HoraFimDada, HoraInicioEvento, HoraFimEvento, Horas) :-
        HoraInicioEvento =< HoraFimDada,
        HoraFimEvento >= HoraInicioDada,
        Horas is min(HoraFimDada, HoraFimEvento) - max(HoraInicioDada, HoraInicioEvento).

/*numHorasOcupadas/6 eh um predicado que recebe um periodo(Periodo), um tipo de 
sala(TipoSala), um dia da semana(DiaSemana), uma hora inicial(HoraInicial), uma
hora final(HoraFim) eh devolve o numero de horas ocupadas nas salas do TipoSala
entre HoraInicio eh HoraFim no DiaSemana eh no Periodo*/

numHorasOcupadas(Periodo, TipoSala, DiaSemana, HoraInicio, HoraFim, SomaHoras) :- 
        salas(TipoSala, Salas),semestre([Periodo],ListaPeriodosSem),
        findall(Duracao,
                (member(Sala, Salas),evento(ID,_,_,_,Sala),
                member(Periodos,ListaPeriodosSem),
                horario(ID,DiaSemana,HoraInicioEvento,HoraFimEvento,_,Periodos),
                ocupaSlot(HoraInicio,HoraFim,HoraInicioEvento,HoraFimEvento,
                Duracao)),
                Duracoes),
        sumlist(Duracoes, SomaHoras).

/*ocupacaoMax/4 eh um predicado que calcula o numero maximo de horas(Max) entre 
uma hora inicial(HoraInicio) eh uma hora final(HoraFim) em que salas do TipoSala
podem estar ocupadas*/

ocupacaoMax(TipoSala, HoraInicio, HoraFim, Max) :- 
        salas(TipoSala, Salas), length(Salas,L),
        Max is L * (HoraFim - HoraInicio).

/*percentagem/3 eh um predicado divide SomaHoras por Max multiplica o resultado
por 100 eh devolve o valor em Percentagem*/

percentagem(SomaHoras, Max, Percentagem) :- 
        Percentagem is SomaHoras / Max * 100.

/*ocupacaoCritica/6 eh um predicado que recebe uma hora inicial(HoraInicio), uma
hora final(HoraFim), um valor correspondente a uma percentagem(Threshold) eh
devolve Resultados sendo este uma lista ordenada de tuplos do tipo
casosCriticos(DiaSemana, TipoSala, Percentagem) ou seja um dia da semana, um
tipo de sala eh a sua percentagem de ocupacao, entre o intervalo de tempo
compreendido entre HoraInicio eh HoraFim eh cuja ocupacao relativa a esses
elementos esta acima de um dado valor critico(Threshold)*/

ocupacaoCritica(HoraInicio, HoraFim, Threshold, Resultados) :-
        findall(casosCriticos(DiaSemana,TipoSala,PercentagemArr),
        (salas(TipoSala, _), 
        member(DiaSemana,[segunda-feira, terca-feira, quarta-feira, quinta-feira, sexta-feira]),
        numHorasOcupadas(_, TipoSala, DiaSemana, HoraInicio, HoraFim, SomaHoras),
        ocupacaoMax(TipoSala, HoraInicio, HoraFim, Max),
        percentagem(SomaHoras, Max, Percentagem),
        Percentagem > Threshold,PercentagemArr is ceiling(Percentagem)), 
        ResultadosNOrd), 
        sort(ResultadosNOrd, Resultados).

/*---------------------------------------------------------------------------*/
/*-------------3.4-And now for something completely different----------------*/
/*---------------------------------------------------------------------------*/

/*cab1/2 eh um predicado que verifica se a pessoa(NomePessoa) esta sentada a
cabeceira mais perto da lareira ou seja na quarta posicao de OcupacaoMesa*/

cab1(NomePessoa, OcupacaoMesa) :-
        nth1(4, OcupacaoMesa, NomePessoa).

/*cab2/2 eh um predicado que verifica se a pessoa(NomePessoa) esta sentada a
cabeceira afastada da lareira ou seja na quinta posicao de OcupacaoMesa*/

cab2(NomePessoa, OcupacaoMesa) :-
        nth1(5, OcupacaoMesa, NomePessoa).

/*honra/2 eh um predicado que verifica se uma pessoa(NomePessoa1) esta sentada a
esta sentada numa das cabeceiras ou seja na quarta ou quinta posicao de 
OcupacaoMesa eh a outra pessoa(NomePessoa2) se encontra sentada a sua direita
ou seja na terceira ou sexta posicao consoante a posicao da outra pessoa*/

honra(NomePessoa1, NomePessoa2, OcupacaoMesa) :-
        (nth1(4, OcupacaoMesa, NomePessoa1), nth1(6, OcupacaoMesa, NomePessoa2))
        ;
        (nth1(5, OcupacaoMesa, NomePessoa1), nth1(3, OcupacaoMesa, NomePessoa2)).

/*lado/3 eh um predicado que verifica se uma pessoa(NomePessoa1) esta sentada ao 
lado de outra pessoa(NomePessoa2) ou seja se sao elementos seguidos em
OcupacaoMesa eh nao se encontram nem na quarta nem na quinta posicao, posicoes 
das cabeceiras*/

lado(NomePessoa1, NomePessoa2, OcupacaoMesa) :-
        (nextto(NomePessoa1, NomePessoa2, OcupacaoMesa)
        ;
        nextto(NomePessoa2, NomePessoa1, OcupacaoMesa)),
        \+ cab1(NomePessoa1, OcupacaoMesa),
        \+ cab2(NomePessoa1, OcupacaoMesa),
        \+ cab1(NomePessoa2, OcupacaoMesa),
        \+ cab2(NomePessoa2, OcupacaoMesa).


/*naoLado/3 eh um predicado que verifica se uma pessoa(NomePessoa1) nao esta 
sentada ao lado de outra pessoa(NomePessoa2) ou seja a negacao do predicado
lado/3*/

naoLado(NomePessoa1, NomePessoa2, OcupacaoMesa) :-
        \+ lado(NomePessoa1, NomePessoa2, OcupacaoMesa).

/*frente/3 eh um predicado que verifica se uma pessoa(NomePessoa1) esta sentada 
em frente a outra pessoa(NomePessoa2) eh nao se encontram nem na quarta nem na 
quinta posicao, posicoes das cabeceiras*/

frente(NomePessoa1, NomePessoa2, OcupacaoMesa) :-
        nth1(Index1, OcupacaoMesa, NomePessoa1),
        nth1(Index2, OcupacaoMesa, NomePessoa2),
        abs(Index1 - Index2) =:= 5,
        \+ cab1(NomePessoa1, OcupacaoMesa),
        \+ cab2(NomePessoa1, OcupacaoMesa),
        \+ cab1(NomePessoa2, OcupacaoMesa),
        \+ cab2(NomePessoa2, OcupacaoMesa).

/*naoFrente/3 eh um predicado que verifica se uma pessoa(NomePessoa1) nao esta 
sentada em frente a outra pessoa(NomePessoa2) ou seja a negacao do predicado
frente/3*/

naoFrente(NomePessoa1, NomePessoa2, OcupacaoMesa) :-
        \+ frente(NomePessoa1, NomePessoa2, OcupacaoMesa).

/*separa_lista/2 eh um predicado auxiliar que recebe uma lista eh devolve uma
lista de 3 listas, a primeira constituida pelos 3 primeiros elementos, a segunda
pelo quarto eh quinto eh a terceira pelos ultimos tres*/

separa_lista([A,B,C,D,E,F,G,H],[[A,B,C],[D,E],[F,G,H]]).

/*verifica_Restricoes/3 eh um predicado auxiliar que aplica um conjunto de
restricoes a uma lista(OcupacaoMesaAtual) eh devolve a lista com as restricoes
aplicadas(OcupacaoMesa)*/

verifica_Restricoes([],_,_) :- !.
verifica_Restricoes([Restricao|Restricoes],OcupacaoMesaAtual, OcupacaoMesa) :-
        call(Restricao, OcupacaoMesaAtual),
        verifica_Restricoes(Restricoes, OcupacaoMesaAtual,OcupacaoMesa),
        separa_lista(OcupacaoMesaAtual,OcupacaoMesa).

/*ocupacaoMesa/3 eh um predicado que recebe uma lista de oito elementos,
aplica-lhes uma lista de restricoes originando uma lista de tres listas com os
elementos organizados conforme as restricoes
permutation gera todos as possibilidades
verifica_Restricoes seleciona a possibilidade que respeita todas as restricoes
impostas*/

ocupacaoMesa(ListaPessoas, ListaRestricoes, OcupacaoMesa) :-
        permutation(ListaPessoas, Ocupacao),
        verifica_Restricoes(ListaRestricoes,Ocupacao,OcupacaoMesa).