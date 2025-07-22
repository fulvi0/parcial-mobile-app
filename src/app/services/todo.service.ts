import { Injectable } from '@angular/core';
import { BehaviorSubject } from 'rxjs';
import { TodoList, Task } from '../models/todo.model';

@Injectable({
  providedIn: 'root'
})
export class TodoService {
  private todoListsSubject = new BehaviorSubject<TodoList[]>([]);
  public todoLists$ = this.todoListsSubject.asObservable();

  private colors = ['primary', 'secondary', 'tertiary', 'success', 'warning', 'danger'];
  private icons = ['list-outline', 'briefcase-outline', 'home-outline', 'heart-outline', 'star-outline', 'rocket-outline'];

  constructor() {
    this.loadSampleData();
  }

  private loadSampleData() {
    const sampleLists: TodoList[] = [
      {
        id: '1',
        title: 'Proyecto Personal',
        description: 'Tareas relacionadas con mi desarrollo personal',
        createdAt: new Date(),
        isCompleted: false,
        color: 'primary',
        icon: 'person-outline',
        tasks: [
          {
            id: 't1',
            title: 'Leer libro de productividad',
            description: 'Terminar "Atomic Habits" de James Clear',
            priority: 'high',
            category: 'personal',
            dueDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
            dueTime: '18:00',
            createdAt: new Date(),
            isCompleted: false
          }
        ]
      },
      {
        id: '2',
        title: 'Tareas del Trabajo',
        description: 'Proyectos y tareas laborales',
        createdAt: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000),
        isCompleted: false,
        color: 'success',
        icon: 'briefcase-outline',
        tasks: []
      }
    ];

    this.todoListsSubject.next(sampleLists);
  }

  getTodoLists(): TodoList[] {
    return this.todoListsSubject.value;
  }

  createTodoList(list: Omit<TodoList, 'id' | 'createdAt' | 'tasks'>): void {
    const newList: TodoList = {
      ...list,
      id: this.generateId(),
      createdAt: new Date(),
      tasks: []
    };

    const currentLists = this.todoListsSubject.value;
    this.todoListsSubject.next([...currentLists, newList]);
  }

  updateTodoList(listId: string, updates: Partial<TodoList>): void {
    const currentLists = this.todoListsSubject.value;
    const updatedLists = currentLists.map(list =>
      list.id === listId ? { ...list, ...updates } : list
    );
    this.todoListsSubject.next(updatedLists);
  }

  deleteTodoList(listId: string): void {
    const currentLists = this.todoListsSubject.value;
    const filteredLists = currentLists.filter(list => list.id !== listId);
    this.todoListsSubject.next(filteredLists);
  }

  addTaskToList(listId: string, task: Omit<Task, 'id' | 'createdAt'>): void {
    const newTask: Task = {
      ...task,
      id: this.generateId(),
      createdAt: new Date()
    };

    const currentLists = this.todoListsSubject.value;
    const updatedLists = currentLists.map(list =>
      list.id === listId
        ? { ...list, tasks: [...list.tasks, newTask] }
        : list
    );

    this.todoListsSubject.next(updatedLists);
  }

  updateTask(listId: string, taskId: string, updates: Partial<Task>): void {
    const currentLists = this.todoListsSubject.value;
    const updatedLists = currentLists.map(list =>
      list.id === listId
        ? {
            ...list,
            tasks: list.tasks.map(task =>
              task.id === taskId ? { ...task, ...updates } : task
            )
          }
        : list
    );

    this.todoListsSubject.next(updatedLists);
  }

  deleteTask(listId: string, taskId: string): void {
    const currentLists = this.todoListsSubject.value;
    const updatedLists = currentLists.map(list =>
      list.id === listId
        ? {
            ...list,
            tasks: list.tasks.filter(task => task.id !== taskId)
          }
        : list
    );

    this.todoListsSubject.next(updatedLists);
  }

  shareTodoList(listId: string): string {
    const list = this.todoListsSubject.value.find(l => l.id === listId);
    if (!list) return '';

    const shareText = `📋 ${list.title}\n\n${list.tasks.map(task =>
      `${task.isCompleted ? '✅' : '⭕'} ${task.title}`
    ).join('\n')}`;

    return shareText;
  }

  private generateId(): string {
    return Math.random().toString(36).substr(2, 9);
  }
}
