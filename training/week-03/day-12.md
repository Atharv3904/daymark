We'll give an AI agent only the method signatures from multiple classes, identify duplicated patterns, and extract reusable generic wrappers instead of sending complete implementation files.

Today's deliverable: A generic caching and pagination utility layer that avoids duplicated serialization logic.

what is generic ?
generic is used to solve the duplicate/repeatative work and avoid tight coupling.

instead of creating three repeated/duplicate class and they have different datatype but same structure
Generics solve this duplication.

We write one reusable class:
class Paginated<T> {
final List<T> items;
final int currentPage;
final int totalPages;

const Paginated({
required this.items,
required this.currentPage,
required this.totalPages,
});
}

Here,

1. Generics — Write once, use with different data types . T is a type parameter. It acts as a placeholder for the actual type.
   The code is almost the same.

With Generics, we create one reusable class:
class DataBox<T> {
List<T> items = [];
}

Now use it:
final tasks = DataBox<Task>();
final categories = DataBox<Category>();
final transactions = DataBox<Transaction>();

Remember: T is a placeholder for a data type.

How do we use Paginated<T>?
final Paginated<Task> taskPage = Paginated<Task>(
items: tasks,
currentPage: 1,
totalPages: 5,
);
final Paginated<Category> categoryPage = Paginated<Category>(
items: categories,
currentPage: 1,
totalPages: 3,
);

generic made a class generic and accept any type.
bounded generic - everytime we don't want a generic class accept every type. so we Set rules for allowed types

factory pattern - centralize object creation -

factory caching - reuse already-created object
imagine you request same task object multiple times. instead of creating new object everytime store it and reuse it.

class CacheFactory<T> {
final Map<String, T> cache = {};

T getOrCreate(String key, T Function() create) {
return cache.putIfAbsent(key, create);
}
}

singleton vs Dependency injection -

in singleton you create one global instance and other classes is dependent on that instance.
Singleton: A class provides a globally accessible shared instance.

dependency injection- instead of finding or creating depensdency yourself receive it from outside.

AI Technique - Boilerplate consolidation prompt - Suppose three repositories contain similar methods:

// TaskRepository
Future<List<Task>> getTasks(int page);

// CategoryRepository
Future<List<Category>> getCategories(int page);

// TransactionRepository
Future<List<Transaction>> getTransactions(int page);

Instead of giving AI all three complete files, give it only the method signatures.
Ask:
Identify duplicated pagination logic and suggest one reusable generic class called Paginated<T>.

AI can recognize the common pattern and suggest a reusable abstraction.

Day 12 — Remember these five concepts
Concept Simple meaning
Generics One class, multiple data types
Bounded Generics Generics with restrictions
Factory Centralized object creation
Factory Caching Reuse previously created objects
Dependency Injection Pass dependencies from outside

Today's overall objective
Write reusable code. Avoid duplication.
Instead of creating separate implementations for Tasks, Categories and Transactions, identify common logic and extract generic utilities.

what is pagination - deviding a large amount of data into smaller pages. instead of displaying everything at once.

1. Real-world example
   Imagine your DayMark app has 100 tasks.

If you display all 100 tasks on one screen, the user has to scroll through a long list.

Instead, divide them into pages.
If each page contains 10 tasks:
Page Tasks
Page 1 Tasks 1–10
Page 2 Tasks 11–20
Page 3 Tasks 21–30
... ...
Page 10 Tasks 91–100

This is pagination.

suppose we have this three classes for task , trasaction , categories.

so instead of creating this three differnent pagination classes. we create one generic class.

class Paginated<T> {
final List<T> items;
final int currentPage;
final int totalPages;
final int totalItems;

const Paginated({
required this.items,
required this.currentPage,
required this.totalPages,
required this.totalItems,
});

bool get hasNextPage => currentPage < totalPages;

bool get hasPreviousPage => currentPage > 1;
}

4. How does pagination work with an API?
   Suppose your backend provides this endpoint:
   GET /tasks?page=1&limit=10

Meaning:

- page=1: Fetch the first page.
- limit=10: Fetch 10 tasks.
  The backend might return:

1. What problem does caching solve?
   Imagine your DayMark Dashboard requests the same task repeatedly.

Without caching:

- Request task.
- Create or fetch task again.
- Repeat the same work unnecessarily.
  With caching:
- Check whether the task already exists.
- If it exists, reuse it.
- If it doesn't, create it and store it.
  Caching = Temporarily storing data so it can be reused faster.
