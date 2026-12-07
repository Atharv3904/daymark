Day 13 — Dependency Injection & Composition Roots -

Today we'll learn how to connect different parts of an application without tightly coupling them.

According to your curriculum, Day 13 covers:

1. Dependency Injection (DI)
2. Constructor Injection
3. Interface wiring
4. Composition Roots
5. Contract-Graph Prompting
   Today's deliverable: A reusable DI wiring skill and a decoupled Composition Root.

Lesson 1 — Why do we need Dependency Injection?
Let's use your DayMark application.

Imagine you have these components:

- TaskRemoteDataSource
- TaskRepository
- TaskCubit
- DashboardPage
  They depend on each other.

For example:

- TaskRepository needs TaskRemoteDataSource.
- TaskCubit needs TaskRepository.
- DashboardPage needs TaskCubit.

The problem without DI
Suppose TaskCubit creates its own repository:
class TaskCubit {
final TaskRepository repository = TaskRepository();
}

And TaskRepository creates its own data source:
class TaskRepository {
final TaskRemoteDataSource dataSource =
TaskRemoteDataSource();
}

What's the problem?

1. TaskCubit controls repository creation.
2. TaskRepository controls data-source creation.
3. Replacing an implementation becomes difficult.
4. Unit testing becomes harder because dependencies are created internally.
   This creates tight coupling.

Lesson 2 — Solve it with Constructor Injection
Instead of creating dependencies inside a class, pass them through its constructor.

class TaskCubit extends Cubit<TaskState> {
final TaskRepository repository;

TaskCubit({
required this.repository,
}) : super(TaskInitial());
}

Now TaskCubit doesn't create or control the repository. It simply receives it.

Why is this better?
Suppose tomorrow you want to use a local database instead of a remote API.

You can create another implementation:
class TaskLocalRepository implements TaskRepository {
@override
Future<List<Task>> getTasks() async {
// Fetch tasks from local database
return [];
}
}

TaskCubit doesn't need to change. You inject the new implementation instead.

Lesson 3 — What is a Composition Root?
We've solved the problem of creating dependencies inside classes.

But now consider this:

Who creates TaskRemoteDataSourceImpl?

Who creates TaskRepositoryImpl?

Who passes the repository into TaskCubit?

We need one central place to connect everything.

That place is called the Composition Root.

Simple explanation
A Composition Root is the place where we create concrete objects and connect their dependencies.
Instead of each class creating its own dependencies, the Composition Root handles the wiring.

Lesson 6 — Day 13 AI Technique: Contract-Graph Prompting
This is the special technique mentioned in your PDF.

Instead of giving an AI agent all implementation files, provide only:

- Abstract interface names
- Constructor signatures
- Required dependency relationships
  ex - TaskRemoteDataSource
  Constructor: TaskRemoteDataSourceImpl()

TaskRepository
Constructor:
TaskRepositoryImpl(TaskRemoteDataSource dataSource)

TaskCubit
Constructor:
TaskCubit(TaskRepository repository)

Objective:
Generate the dependency registration module.

Rules:

- Use constructor injection.
- Depend on abstractions.
- Register concrete implementations.
- Do not read implementation files.
- Do not modify feature classes.
  This is Contract-Graph Prompting: provide the dependency contracts, then generate the wiring module.

## skill.md -

name: dart-di-wiring
description: Generates dependency registration modules and composition roots from Dart interface and constructor contracts.

---

# Dart DI Wiring Skill

## Objective

Generate decoupled dependency injection and composition-root modules.

## Input

- Abstract interface names
- Concrete implementation names
- Constructor signatures
- Dependency relationships

## Rules

1. Depend on abstractions, not concrete classes.
2. Use constructor injection.
3. Register concrete implementations at the composition root.
4. Do not instantiate dependencies inside business classes.
5. Do not modify feature implementations.
6. Avoid unnecessary Singleton dependencies.
7. Preserve existing architecture and naming conventions.

## Output

- Dependency graph
- DI registration module
- Composition root
- Required imports
- Missing dependency report

## Verification

- Run dart analyze --fatal-infos
- Run dart test
- Verify dependencies can be replaced with test implementations.

Step 8 — Contract-Graph Prompting

**TASK: Generate the DayMark Dependency Injection Module**

**INPUT — Dependency Contracts**

```dart
TaskRemoteDataSource
TaskRemoteDataSourceImpl(TaskRemoteDataSource dependencies: none)

TaskRepository
TaskRepositoryImpl(TaskRemoteDataSource dataSource)

TaskCubit
TaskCubit(TaskRepository repository)
```

**OBJECTIVE**
Generate the dependency registration module and Composition Root.

**RULES**

- Read the relevant DI wiring skill.
- Use constructor injection.
- Depend on abstract interfaces.
- Register concrete implementations.
- Do not modify feature classes.
- Report missing dependencies.
- Report the files and constructor contracts actually read.

**OUTPUT**

1. Dependency graph.
2. DI registration module.
3. Composition Root.
4. Verification results.
