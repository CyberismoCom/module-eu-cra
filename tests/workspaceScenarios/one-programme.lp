% remove: eucra_34n4guw9 eucra_2lffm5ie eucra_rmogranb
%
% A workspace with exactly one governance programme, "CRA test home". The test homes of the CRA
% basics library are removed. secdeva links a project to a programme automatically only when the
% workspace has one programme (secdeva/calculations/projectProgramme).
%
% "Test content" has a project at the root of the workspace, outside "CRA test home", and a
% project inside that project.

eucra_test_programmeProject(Title, Project) :-
    Title = ("Programme test: project at the root of the workspace"; "Programme test: project inside a project at the root"),
    base_projectCardType(Project, "secdeva/cardTypes/project2"),
    field(Project, "title", Title).

eucra_test_home(Home) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "title", "CRA test home").

eucra_test("the workspace has one programme").
eucra_test_ok("the workspace has one programme") :-
    secdeva_programmeCount(1).

eucra_test("E21-1 the project at the root is governed by the only programme").
eucra_test_ok("E21-1 the project at the root is governed by the only programme") :-
    eucra_test_programmeProject("Programme test: project at the root of the workspace", Project),
    eucra_test_home(Home),
    link(Project, Home, "ismsa/linkTypes/governedBy"),
    ismsa_programmeOf(Project, Home).

eucra_test("E21-2 a project inside another project gets no link, and finds the programme through the project above it").
eucra_test_ok("E21-2 a project inside another project gets no link, and finds the programme through the project above it") :-
    eucra_test_programmeProject("Programme test: project inside a project at the root", Project),
    eucra_test_home(Home),
    not link(Project, _, "ismsa/linkTypes/governedBy"),
    ismsa_programmeOf(Project, Home).

eucra_test("E21-4 the linked project has no policy failure and no notification about the programme").
eucra_test_ok("E21-4 the linked project has no policy failure and no notification about the programme") :-
    eucra_test_programmeProject("Programme test: project at the root of the workspace", Project),
    not base_policyCheckFailure(Project, "Governance programme", _, _),
    not notification(Project, "Governance programme", _, _).

result((fail, Text)) :- eucra_test(Text), not eucra_test_ok(Text).
