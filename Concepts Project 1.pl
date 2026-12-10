assign_proctors(AllTAs,Quizzes,TeachingSchedule,ProctoringSchedule):-
	free_schedule(AllTas, TeachingSchedule, FreeSchedule),!,
	assign_quizzes(Quizzes, FreeSchedule, ProctoringSchedule).
 
free_schedule(AllTAs , TeachingSchedule , FreeSchedule):-
    free_schedule_h(AllTAs , 0 , TeachingSchedule , FreeSchedule).

free_schedule_h(_,6,_,[]).
free_schedule_h(AllTAs,Code,TeachingSchedule, FreeSchedule):-
    codeDay(Day,Code),
    FreeSchedule = [H1|T2],
    freeTAs(AllTAs,TeachingSchedule,Day,1,Cnt,Slot1),
    freeTAs(AllTAs,TeachingSchedule,Day,2,Cnt,Slot2),
    freeTAs(AllTAs,TeachingSchedule,Day,3,Cnt,Slot3),
    freeTAs(AllTAs,TeachingSchedule,Day,4,Cnt,Slot4),
    freeTAs(AllTAs,TeachingSchedule,Day,5,Cnt,Slot5),
    H1 = day(Day,[Slot1,Slot2,Slot3,Slot4,Slot5]),
    Code1 is Code + 1,
    free_schedule_h(AllTAs,Code1,TeachingSchedule,T2).

freeTAs(AllTAs,TeachingSchedule,Day,Slot,Count,Result):-
    busyTAs(AllTAs,TeachingSchedule,Day,Slot,Count,BusyTAs),      
    freeTAs_helper(AllTAs,BusyTAs,FreeTAs), 		
    permutation(FreeTAs,Result).

busyTAs(AllTAs,TeachingSchedule,Day,Slot,_,BusyTAs):-
    dayOff(AllTAs,Day,DayOff_TAs),
    busyTeaching(TeachingSchedule,Day,Slot,TeachingTAs),
    append(DayOff_TAs,TeachingTAs,BusyTAs).

dayOff([],_,[]).

dayOff(AllTAs,Day,DayOff_TAs):-
    AllTAs = [ta(_, Day2)|T1],
    Day\=Day2,
    dayOff(T1,Day,DayOff_TAs).

dayOff(AllTAs,Day,DayOff_TAs):-
    AllTAs = [ta(Name, Day)|T1],
    DayOff_TAs = [Name|T2],
    dayOff(T1,Day,T2).



busyTeaching(TeachingSchedule,Day,Slot,TeachingTAs):-
    codeDay(Day,NumDay),
    NumDay1 is NumDay + 1,
    free_at_slot(NumDay1,TeachingSchedule,day(_,SlotsList)),
    free_at_slot(Slot,SlotsList,TeachingTAs).

freeTAs_helper([], _, []).
freeTAs_helper(AllTAs,BusyTAs,Result):-
    AllTAs = [ta(Name, _)|T],
    member(Name,BusyTAs),
    freeTAs_helper(T,BusyTAs,Result).

freeTAs_helper(AllTAs,BusyTAs,Result):-
    AllTAs = [ta(Name, _)|T],
    \+member(Name,BusyTAs),
    Result = [Name|TF],
    freeTAs_helper(T,BusyTAs,TF).
    

codeDay(sat,0).
codeDay(sun,1).
codeDay(mon,2).
codeDay(tue,3).
codeDay(wed,4).
codeDay(thu,5).


assign_quizzes([], _, []).
assign_quizzes([H|T], FreeSchedule, ProctoringSchedule) :- 
	assign_quizzes_helper([H|T],FreeSchedule,[],ProctoringSchedule).
    

assign_quizzes_helper([], _, Acc, Acc).
assign_quizzes_helper([H|T], FreeSchedule, Acc, ProctoringSchedule):-
	H = quiz(Subject, Day, Slot, TaNum),
	day_list_find(Day, FreeSchedule, DayList ),
	free_at_slot(Slot, DayList, FreeTAs),
	assign_quiz(H, FreeSchedule, AssignedTAs),
	P = proctors(H, AssignedTAs),
	append(Acc, [P], NewAcc),
	assign_quizzes_helper(T, FreeSchedule, NewAcc, ProctoringSchedule).


assign_quiz(Quiz, FreeSchedule, AssignedTAs):-
	Quiz = quiz(Subject, Day, Slot, TaNum),
	FreeSchedule = [day(sat, SatList),
                    day(sun, SunList),
                    day(mon, MonList),
                    day(tue, TueList),
                    day(wed, WedList),
                    day(thu, ThuList)],
	day_list_find(Day, FreeSchedule, DayList),
	free_at_slot(Slot, DayList, FreeTA),
	length(FreeTA, N), N >= TaNum,
	permutation(FreeTA, PermFreeTA),
	assignedTAs_help(TaNum, PermFreeTA, AssignedTAs).	

day_list_find(sat, [day(sat,SatList)|_], SatList).
day_list_find(sun, [_|[day(sun,SunList)|_]], SunList).
day_list_find(mon, [_|[_|[day(mon,MonList)|_]]], MonList).
day_list_find(tue, [_|[_|[_|[day(tue,TueList)|_]]]], TueList).
day_list_find(wed, [_|[_|[_|[_|[day(wed,WedList)|_]]]]], WedList).
day_list_find(thu, [_|[_|[_|[_|[_|[day(thu,ThuList)|_]]]]]], ThuList).
	
	
free_at_slot(1,[H|_],H).
free_at_slot(SlotNum,[H|X],Slot):-
	SlotNum > 1,
	NewNum is SlotNum - 1,
	free_at_slot(NewNum,X,Slot).

assignedTAs_help(TaNum, FreeTA, AssignedTAs):-
	length(AssignedTAs, TaNum),
    append(AssignedTAs, _, FreeTA).
	