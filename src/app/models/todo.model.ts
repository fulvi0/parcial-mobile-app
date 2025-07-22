export interface TodoList {
  id: string;
  title: string;
  description?: string;
  createdAt: Date;
  completedAt?: Date;
  isCompleted: boolean;
  tasks: Task[];
  color: string;
  icon: string;
}

export interface Task {
  id: string;
  title: string;
  description?: string;
  priority: 'high' | 'medium' | 'low';
  category: 'personal' | 'trabajo' | 'hogar';
  dueDate?: Date;
  dueTime?: string;
  createdAt: Date;
  isCompleted: boolean;
}
