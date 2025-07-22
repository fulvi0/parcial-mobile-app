#!/bin/zsh

# 🔧 Script de Corrección para Errores de Ionic ToDo App
# Soluciona todos los errores de compilación detectados

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_header() {
    echo -e "${PURPLE}🔧 $1${NC}"
}

print_header "Corrigiendo errores de compilación de Ionic..."

# 1. Corregir home.page.ts - Agregar métodos faltantes
print_info "Corrigiendo home.page.ts..."

cat > src/app/home/home.page.ts << 'EOF'
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonicModule, ModalController, AlertController, ActionSheetController, ToastController } from '@ionic/angular';
import { TodoService } from '../services/todo.service';
import { TodoList } from '../models/todo.model';
import { CreateListModalComponent } from '../components/create-list-modal/create-list-modal.component';
import { TaskDetailModalComponent } from '../components/task-detail-modal/task-detail-modal.component';

@Component({
  selector: 'app-home',
  templateUrl: 'home.page.html',
  styleUrls: ['home.page.scss'],
  standalone: true,
  imports: [CommonModule, FormsModule, IonicModule]
})
export class HomePage implements OnInit {
  todoLists: TodoList[] = [];
  searchTerm: string = '';
  filteredLists: TodoList[] = [];

  constructor(
    private todoService: TodoService,
    private modalCtrl: ModalController,
    private alertCtrl: AlertController,
    private actionSheetCtrl: ActionSheetController,
    private toastCtrl: ToastController
  ) {}

  ngOnInit() {
    this.todoService.todoLists$.subscribe(lists => {
      this.todoLists = lists;
      this.filterLists();
    });
  }

  filterLists() {
    if (!this.searchTerm.trim()) {
      this.filteredLists = this.todoLists;
    } else {
      this.filteredLists = this.todoLists.filter(list =>
        list.title.toLowerCase().includes(this.searchTerm.toLowerCase()) ||
        list.description?.toLowerCase().includes(this.searchTerm.toLowerCase())
      );
    }
  }

  async openCreateListModal() {
    const modal = await this.modalCtrl.create({
      component: CreateListModalComponent,
      presentingElement: await this.modalCtrl.getTop()
    });

    await modal.present();
  }

  async openTaskDetailModal(listId: string) {
    const modal = await this.modalCtrl.create({
      component: TaskDetailModalComponent,
      componentProps: { listId },
      presentingElement: await this.modalCtrl.getTop()
    });

    await modal.present();
  }

  async presentListOptions(list: TodoList) {
    const actionSheet = await this.actionSheetCtrl.create({
      header: list.title,
      buttons: [
        {
          text: 'Compartir Lista',
          icon: 'share-outline',
          handler: () => this.shareList(list.id)
        },
        {
          text: list.isCompleted ? 'Marcar como Pendiente' : 'Completar Lista',
          icon: list.isCompleted ? 'radio-button-off-outline' : 'checkmark-circle-outline',
          handler: () => this.toggleListCompletion(list.id)
        },
        {
          text: 'Eliminar Lista',
          icon: 'trash-outline',
          role: 'destructive',
          handler: () => this.confirmDeleteList(list.id)
        },
        {
          text: 'Cancelar',
          icon: 'close',
          role: 'cancel'
        }
      ]
    });

    await actionSheet.present();
  }

  async shareList(listId: string) {
    const shareText = this.todoService.shareTodoList(listId);

    if (navigator.share) {
      try {
        await navigator.share({
          title: 'Mi Lista de Tareas',
          text: shareText
        });
      } catch (error) {
        this.fallbackShare(shareText);
      }
    } else {
      this.fallbackShare(shareText);
    }
  }

  async fallbackShare(text: string) {
    if (navigator.clipboard) {
      await navigator.clipboard.writeText(text);
      const toast = await this.toastCtrl.create({
        message: 'Lista copiada al portapapeles',
        duration: 2000,
        color: 'success',
        position: 'bottom'
      });
      await toast.present();
    }
  }

  toggleListCompletion(listId: string) {
    const list = this.todoLists.find(l => l.id === listId);
    if (list) {
      this.todoService.updateTodoList(listId, {
        isCompleted: !list.isCompleted,
        completedAt: !list.isCompleted ? new Date() : undefined
      });
    }
  }

  async confirmDeleteList(listId: string) {
    const list = this.todoLists.find(l => l.id === listId);
    if (!list) return;

    const alert = await this.alertCtrl.create({
      header: 'Confirmar Eliminación',
      message: `¿Estás seguro de que deseas eliminar "${list.title}"? Esta acción no se puede deshacer.`,
      buttons: [
        {
          text: 'Cancelar',
          role: 'cancel'
        },
        {
          text: 'Eliminar',
          role: 'destructive',
          handler: () => {
            this.todoService.deleteTodoList(listId);
          }
        }
      ]
    });

    await alert.present();
  }

  getTasksProgress(list: TodoList): { completed: number; total: number; percentage: number } {
    const total = list.tasks.length;
    const completed = list.tasks.filter(task => task.isCompleted).length;
    const percentage = total > 0 ? (completed / total) * 100 : 0;

    return { completed, total, percentage };
  }

  getPriorityTasksCount(list: TodoList): { high: number; medium: number; low: number } {
    const pendingTasks = list.tasks.filter(task => !task.isCompleted);
    return {
      high: pendingTasks.filter(task => task.priority === 'high').length,
      medium: pendingTasks.filter(task => task.priority === 'medium').length,
      low: pendingTasks.filter(task => task.priority === 'low').length
    };
  }

  // Métodos para corregir errores de template
  getCompletedCount(): number {
    return this.todoLists.filter(l => l.isCompleted).length;
  }

  getPendingCount(): number {
    return this.todoLists.filter(l => !l.isCompleted).length;
  }

  trackByListId(index: number, list: TodoList): string {
    return list.id;
  }
}
EOF

print_status "home.page.ts corregido"

# 2. Corregir home.page.html - Sintaxis de template
print_info "Corrigiendo home.page.html..."

cat > src/app/home/home.page.html << 'EOF'
<ion-header [translucent]="true">
  <ion-toolbar>
    <ion-title>
      <ion-icon name="clipboard-outline" class="header-icon"></ion-icon>
      TaskMaster Pro
    </ion-title>
    <ion-buttons slot="end">
      <ion-button (click)="openCreateListModal()">
        <ion-icon name="add" slot="icon-only"></ion-icon>
      </ion-button>
    </ion-buttons>
  </ion-toolbar>
</ion-header>

<ion-content [fullscreen]="true">
  <ion-header collapse="condense">
    <ion-toolbar>
      <ion-title size="large">TaskMaster Pro</ion-title>
    </ion-toolbar>
  </ion-header>

  <!-- Search Bar -->
  <ion-searchbar
    [(ngModel)]="searchTerm"
    (ionInput)="filterLists()"
    placeholder="Buscar listas..."
    show-clear-button="focus"
    class="custom-searchbar">
  </ion-searchbar>

  <!-- Stats Card -->
  <ion-card class="stats-card">
    <ion-card-content>
      <ion-grid>
        <ion-row>
          <ion-col size="4">
            <div class="stat-item">
              <ion-icon name="list-outline" color="primary"></ion-icon>
              <div class="stat-number">{{ todoLists.length }}</div>
              <div class="stat-label">Listas</div>
            </div>
          </ion-col>
          <ion-col size="4">
            <div class="stat-item">
              <ion-icon name="checkmark-circle-outline" color="success"></ion-icon>
              <div class="stat-number">{{ getCompletedCount() }}</div>
              <div class="stat-label">Completadas</div>
            </div>
          </ion-col>
          <ion-col size="4">
            <div class="stat-item">
              <ion-icon name="time-outline" color="warning"></ion-icon>
              <div class="stat-number">{{ getPendingCount() }}</div>
              <div class="stat-label">Pendientes</div>
            </div>
          </ion-col>
        </ion-row>
      </ion-grid>
    </ion-card-content>
  </ion-card>

  <!-- Todo Lists -->
  <div class="lists-container">
    <ion-card
      *ngFor="let list of filteredLists; trackBy: trackByListId"
      class="todo-list-card"
      [class.completed]="list.isCompleted">

      <ion-card-header>
        <ion-card-subtitle class="list-date">
          <ion-icon name="calendar-outline"></ion-icon>
          {{ list.createdAt | date:'dd/MM/yyyy' }}
        </ion-card-subtitle>

        <ion-card-title class="list-title">
          <ion-icon [name]="list.icon" [color]="list.color" class="list-icon"></ion-icon>
          {{ list.title }}
        </ion-card-title>

        <p class="list-description" *ngIf="list.description">{{ list.description }}</p>
      </ion-card-header>

      <ion-card-content>
        <!-- Progress Bar -->
        <div class="progress-section">
          <ion-progress-bar
            [value]="getTasksProgress(list).percentage / 100"
            [color]="list.color"
            class="custom-progress">
          </ion-progress-bar>
          <div class="progress-text">
            {{ getTasksProgress(list).completed }} / {{ getTasksProgress(list).total }} tareas completadas
          </div>
        </div>

        <!-- Priority Indicators -->
        <div class="priority-indicators" *ngIf="list.tasks.length > 0">
          <ion-chip
            color="danger"
            *ngIf="getPriorityTasksCount(list).high > 0"
            class="priority-chip">
            <ion-icon name="flame"></ion-icon>
            <ion-label>{{ getPriorityTasksCount(list).high }}</ion-label>
          </ion-chip>
          <ion-chip
            color="warning"
            *ngIf="getPriorityTasksCount(list).medium > 0"
            class="priority-chip">
            <ion-icon name="warning"></ion-icon>
            <ion-label>{{ getPriorityTasksCount(list).medium }}</ion-label>
          </ion-chip>
          <ion-chip
            color="success"
            *ngIf="getPriorityTasksCount(list).low > 0"
            class="priority-chip">
            <ion-icon name="checkmark-circle"></ion-icon>
            <ion-label>{{ getPriorityTasksCount(list).low }}</ion-label>
          </ion-chip>
        </div>

        <!-- Action Buttons -->
        <div class="action-buttons">
          <ion-button
            fill="outline"
            size="small"
            [color]="list.color"
            (click)="openTaskDetailModal(list.id)">
            <ion-icon name="add" slot="start"></ion-icon>
            Agregar Tarea
          </ion-button>

          <ion-button
            fill="clear"
            size="small"
            color="medium"
            (click)="presentListOptions(list)">
            <ion-icon name="ellipsis-vertical" slot="icon-only"></ion-icon>
          </ion-button>
        </div>
      </ion-card-content>
    </ion-card>
  </div>

  <!-- Empty State -->
  <div class="empty-state" *ngIf="filteredLists.length === 0 && searchTerm === ''">
    <ion-icon name="document-text-outline" class="empty-icon"></ion-icon>
    <h3>¡Comienza tu productividad!</h3>
    <p>Crea tu primera lista de tareas para organizar tu día</p>
    <ion-button (click)="openCreateListModal()" color="primary">
      <ion-icon name="add" slot="start"></ion-icon>
      Crear Lista
    </ion-button>
  </div>

  <!-- No Results State -->
  <div class="empty-state" *ngIf="filteredLists.length === 0 && searchTerm !== ''">
    <ion-icon name="search-outline" class="empty-icon"></ion-icon>
    <h3>No se encontraron listas</h3>
    <p>Intenta con otros términos de búsqueda</p>
  </div>

  <!-- Floating Action Button -->
  <ion-fab vertical="bottom" horizontal="end" slot="fixed">
    <ion-fab-button color="primary" (click)="openCreateListModal()">
      <ion-icon name="add"></ion-icon>
    </ion-fab-button>
  </ion-fab>
</ion-content>
EOF

print_status "home.page.html corregido"

# 3. Corregir task-detail-modal.component.ts
print_info "Corrigiendo task-detail-modal.component.ts..."

cat > src/app/components/task-detail-modal/task-detail-modal.component.ts << 'EOF'
import { Component, Input, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonicModule, ModalController, ToastController, AlertController, ActionSheetController } from '@ionic/angular';
import { TodoService } from '../../services/todo.service';
import { TodoList, Task } from '../../models/todo.model';

@Component({
  selector: 'app-task-detail-modal',
  templateUrl: './task-detail-modal.component.html',
  styleUrls: ['./task-detail-modal.component.scss'],
  standalone: true,
  imports: [CommonModule, FormsModule, IonicModule]
})
export class TaskDetailModalComponent implements OnInit {
  @Input() listId!: string;

  todoList!: TodoList;
  showAddTaskForm = false;

  newTask = {
    title: '',
    description: '',
    priority: 'medium' as 'high' | 'medium' | 'low',
    category: 'personal' as 'personal' | 'trabajo' | 'hogar',
    dueDate: '',
    dueTime: ''
  };

  priorities = [
    { value: 'high', label: 'Alta Prioridad', color: 'danger', icon: 'flame' },
    { value: 'medium', label: 'Prioridad Media', color: 'warning', icon: 'warning' },
    { value: 'low', label: 'Baja Prioridad', color: 'success', icon: 'checkmark-circle' }
  ];

  categories = [
    { value: 'personal', label: 'Personal', icon: 'person' },
    { value: 'trabajo', label: 'Trabajo', icon: 'briefcase' },
    { value: 'hogar', label: 'Hogar', icon: 'home' }
  ];

  constructor(
    private modalCtrl: ModalController,
    private todoService: TodoService,
    private toastCtrl: ToastController,
    private alertCtrl: AlertController,
    private actionSheetCtrl: ActionSheetController
  ) {}

  ngOnInit() {
    this.loadTodoList();
    this.todoService.todoLists$.subscribe(lists => {
      const updatedList = lists.find(l => l.id === this.listId);
      if (updatedList) {
        this.todoList = updatedList;
      }
    });
  }

  loadTodoList() {
    const lists = this.todoService.getTodoLists();
    const list = lists.find(l => l.id === this.listId);
    if (list) {
      this.todoList = list;
    }
  }

  dismiss() {
    this.modalCtrl.dismiss();
  }

  toggleAddTaskForm() {
    this.showAddTaskForm = !this.showAddTaskForm;
    if (!this.showAddTaskForm) {
      this.resetForm();
    }
  }

  async addTask() {
    if (!this.newTask.title.trim()) {
      const toast = await this.toastCtrl.create({
        message: 'Por favor ingresa un título para la tarea',
        duration: 2000,
        color: 'warning',
        position: 'top'
      });
      await toast.present();
      return;
    }

    const taskData: Omit<Task, 'id' | 'createdAt'> = {
      title: this.newTask.title,
      description: this.newTask.description,
      priority: this.newTask.priority,
      category: this.newTask.category,
      isCompleted: false
    };

    if (this.newTask.dueDate) {
      taskData.dueDate = new Date(this.newTask.dueDate);
      if (this.newTask.dueTime) {
        taskData.dueTime = this.newTask.dueTime;
      }
    }

    this.todoService.addTaskToList(this.listId, taskData);

    const toast = await this.toastCtrl.create({
      message: '¡Tarea agregada exitosamente!',
      duration: 2000,
      color: 'success',
      position: 'top'
    });
    await toast.present();

    this.resetForm();
    this.showAddTaskForm = false;
  }

  resetForm() {
    this.newTask = {
      title: '',
      description: '',
      priority: 'medium',
      category: 'personal',
      dueDate: '',
      dueTime: ''
    };
  }

  toggleTaskCompletion(task: Task) {
    this.todoService.updateTask(this.listId, task.id, {
      isCompleted: !task.isCompleted
    });
  }

  async presentTaskOptions(task: Task) {
    const actionSheet = await this.actionSheetCtrl.create({
      header: task.title,
      buttons: [
        {
          text: task.isCompleted ? 'Marcar como Pendiente' : 'Completar Tarea',
          icon: task.isCompleted ? 'radio-button-off-outline' : 'checkmark-circle-outline',
          handler: () => this.toggleTaskCompletion(task)
        },
        {
          text: 'Eliminar Tarea',
          icon: 'trash-outline',
          role: 'destructive',
          handler: () => this.confirmDeleteTask(task.id)
        },
        {
          text: 'Cancelar',
          icon: 'close',
          role: 'cancel'
        }
      ]
    });

    await actionSheet.present();
  }

  async confirmDeleteTask(taskId: string) {
    const alert = await this.alertCtrl.create({
      header: 'Confirmar Eliminación',
      message: '¿Estás seguro de que deseas eliminar esta tarea?',
      buttons: [
        {
          text: 'Cancelar',
          role: 'cancel'
        },
        {
          text: 'Eliminar',
          role: 'destructive',
          handler: () => {
            this.todoService.deleteTask(this.listId, taskId);
          }
        }
      ]
    });

    await alert.present();
  }

  getPriorityConfig(priority: string) {
    return this.priorities.find(p => p.value === priority) || this.priorities[1];
  }

  getCategoryConfig(category: string) {
    return this.categories.find(c => c.value === category) || this.categories[0];
  }

  formatDueDate(task: Task): string {
    if (!task.dueDate) return '';

    const date = new Date(task.dueDate);
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);

    if (date.toDateString() === today.toDateString()) {
      return task.dueTime ? `Hoy a las ${task.dueTime}` : 'Hoy';
    } else if (date.toDateString() === tomorrow.toDateString()) {
      return task.dueTime ? `Mañana a las ${task.dueTime}` : 'Mañana';
    } else {
      const dateStr = date.toLocaleDateString('es-ES', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric'
      });
      return task.dueTime ? `${dateStr} a las ${task.dueTime}` : dateStr;
    }
  }

  isOverdue(task: Task): boolean {
    if (!task.dueDate || task.isCompleted) return false;

    const today = new Date();
    const dueDate = new Date(task.dueDate);

    if (task.dueTime) {
      const [hours, minutes] = task.dueTime.split(':');
      dueDate.setHours(parseInt(hours), parseInt(minutes));
    } else {
      dueDate.setHours(23, 59, 59);
    }

    return dueDate < today;
  }

  // Método para el trackBy
  trackByTaskId(index: number, task: Task): string {
    return task.id;
  }

  // Getter para fecha mínima
  get minDate(): string {
    return new Date().toISOString();
  }
}
EOF

print_status "task-detail-modal.component.ts corregido"

# 4. Corregir task-detail-modal.component.html
print_info "Corrigiendo task-detail-modal.component.html..."

cat > src/app/components/task-detail-modal/task-detail-modal.component.html << 'EOF'
<ion-header>
  <ion-toolbar>
    <ion-title>
      <ion-icon [name]="todoList?.icon" [color]="todoList?.color"></ion-icon>
      {{ todoList?.title }}
    </ion-title>
    <ion-buttons slot="end">
      <ion-button (click)="dismiss()">
        <ion-icon name="close" slot="icon-only"></ion-icon>
      </ion-button>
    </ion-buttons>
  </ion-toolbar>
</ion-header>

<ion-content>
  <div class="modal-content">
    <!-- List Info -->
    <ion-card class="list-info-card">
      <ion-card-content>
        <div class="list-header">
          <div class="list-details">
            <h2>{{ todoList?.title }}</h2>
            <p *ngIf="todoList?.description">{{ todoList?.description }}</p>
            <div class="list-meta">
              <ion-chip color="medium">
                <ion-icon name="calendar-outline"></ion-icon>
                <ion-label>{{ todoList?.createdAt | date:'dd/MM/yyyy' }}</ion-label>
              </ion-chip>
              <ion-chip [color]="todoList?.color">
                <ion-icon name="list-outline"></ion-icon>
                <ion-label>{{ todoList?.tasks?.length || 0 }} tareas</ion-label>
              </ion-chip>
            </div>
          </div>
        </div>
      </ion-card-content>
    </ion-card>

    <!-- Add Task Button -->
    <ion-button
      expand="block"
      fill="outline"
      [color]="todoList?.color"
      (click)="toggleAddTaskForm()"
      class="add-task-button">
      <ion-icon [name]="showAddTaskForm ? 'remove' : 'add'" slot="start"></ion-icon>
      {{ showAddTaskForm ? 'Cancelar' : 'Agregar Nueva Tarea' }}
    </ion-button>

    <!-- Add Task Form -->
    <ion-card *ngIf="showAddTaskForm" class="add-task-form">
      <ion-card-header>
        <ion-card-title>Nueva Tarea</ion-card-title>
      </ion-card-header>

      <ion-card-content>
        <ion-item>
          <ion-input
            [(ngModel)]="newTask.title"
            placeholder="Título de la tarea"
            maxlength="100"
            counter="true">
          </ion-input>
        </ion-item>

        <ion-item>
          <ion-textarea
            [(ngModel)]="newTask.description"
            placeholder="Descripción (opcional)"
            maxlength="300"
            counter="true"
            rows="3">
          </ion-textarea>
        </ion-item>

        <!-- Priority Selection -->
        <ion-item>
          <ion-select
            [(ngModel)]="newTask.priority"
            interface="action-sheet"
            placeholder="Seleccionar Prioridad">
            <div slot="label">
              <ion-icon name="flag-outline"></ion-icon>
              Prioridad
            </div>
            <ion-select-option *ngFor="let priority of priorities" [value]="priority.value">
              {{ priority.label }}
            </ion-select-option>
          </ion-select>
        </ion-item>

        <!-- Category Selection -->
        <ion-item>
          <ion-select
            [(ngModel)]="newTask.category"
            interface="action-sheet"
            placeholder="Seleccionar Categoría">
            <div slot="label">
              <ion-icon name="folder-outline"></ion-icon>
              Categoría
            </div>
            <ion-select-option *ngFor="let category of categories" [value]="category.value">
              {{ category.label }}
            </ion-select-option>
          </ion-select>
        </ion-item>

        <!-- Due Date -->
        <ion-item>
          <ion-datetime
            [(ngModel)]="newTask.dueDate"
            presentation="date"
            [min]="minDate"
            placeholder="Seleccionar fecha">
            <div slot="title">
              <ion-icon name="calendar-outline"></ion-icon>
              Fecha de Vencimiento
            </div>
          </ion-datetime>
        </ion-item>

        <!-- Due Time -->
        <ion-item *ngIf="newTask.dueDate">
          <ion-datetime
            [(ngModel)]="newTask.dueTime"
            presentation="time"
            placeholder="Seleccionar hora">
            <div slot="title">
              <ion-icon name="time-outline"></ion-icon>
              Hora de Vencimiento
            </div>
          </ion-datetime>
        </ion-item>

        <ion-button
          expand="block"
          (click)="addTask()"
          [color]="todoList?.color"
          [disabled]="!newTask.title.trim()">
          <ion-icon name="checkmark" slot="start"></ion-icon>
          Agregar Tarea
        </ion-button>
      </ion-card-content>
    </ion-card>

    <!-- Tasks List -->
    <div class="tasks-section" *ngIf="todoList?.tasks && todoList.tasks.length > 0">
      <h3>Tareas ({{ todoList.tasks.length }})</h3>

      <ion-card
        *ngFor="let task of todoList.tasks; trackBy: trackByTaskId"
        class="task-card"
        [class.completed]="task.isCompleted"
        [class.overdue]="isOverdue(task)">

        <ion-card-content>
          <div class="task-header">
            <ion-checkbox
              [(ngModel)]="task.isCompleted"
              (ionChange)="toggleTaskCompletion(task)"
              [color]="todoList.color">
            </ion-checkbox>

            <div class="task-content">
              <h4 [class.completed-text]="task.isCompleted">{{ task.title }}</h4>
              <p *ngIf="task.description" class="task-description">{{ task.description }}</p>

              <div class="task-meta">
                <!-- Priority -->
                <ion-chip [color]="getPriorityConfig(task.priority).color" class="meta-chip">
                  <ion-icon [name]="getPriorityConfig(task.priority).icon"></ion-icon>
                  <ion-label>{{ getPriorityConfig(task.priority).label }}</ion-label>
                </ion-chip>

                <!-- Category -->
                <ion-chip color="medium" class="meta-chip">
                  <ion-icon [name]="getCategoryConfig(task.category).icon"></ion-icon>
                  <ion-label>{{ getCategoryConfig(task.category).label }}</ion-label>
                </ion-chip>

                <!-- Due Date -->
                <ion-chip
                  *ngIf="task.dueDate"
                  [color]="isOverdue(task) ? 'danger' : 'primary'"
                  class="meta-chip">
                  <ion-icon name="calendar-outline"></ion-icon>
                  <ion-label>{{ formatDueDate(task) }}</ion-label>
                </ion-chip>
              </div>

              <div class="task-timestamps">
                <small>
                  <ion-icon name="time-outline"></ion-icon>
                  Creada: {{ task.createdAt | date:'dd/MM/yyyy HH:mm' }}
                </small>
              </div>
            </div>

            <ion-button
              fill="clear"
              size="small"
              (click)="presentTaskOptions(task)">
              <ion-icon name="ellipsis-vertical" slot="icon-only"></ion-icon>
            </ion-button>
          </div>
        </ion-card-content>
      </ion-card>
    </div>

    <!-- Empty Tasks State -->
    <div class="empty-tasks-state" *ngIf="!todoList?.tasks || todoList.tasks.length === 0">
      <ion-icon name="checkmark-done-outline" class="empty-icon"></ion-icon>
      <h3>¡Lista vacía!</h3>
      <p>Agrega tu primera tarea para comenzar</p>
    </div>
  </div>
</ion-content>
EOF

print_status "task-detail-modal.component.html corregido"

# 5. Verificar y actualizar main.ts para standalone components
print_info "Verificando main.ts..."

if [[ ! -f "src/main.ts" ]]; then
    print_error "main.ts no encontrado"
else
    # Verificar si main.ts tiene la configuración correcta
    if ! grep -q "bootstrapApplication" src/main.ts; then
        print_info "Actualizando main.ts para standalone components..."

        cat > src/main.ts << 'EOF'
import { bootstrapApplication } from '@angular/platform-browser';
import { RouteReuseStrategy, provideRouter, withPreloading, PreloadAllModules } from '@angular/router';
import { IonicRouteStrategy, provideIonicAngular } from '@ionic/angular/standalone';

import { routes } from './app/app.routes';
import { AppComponent } from './app/app.component';

bootstrapApplication(AppComponent, {
  providers: [
    { provide: RouteReuseStrategy, useClass: IonicRouteStrategy },
    provideIonicAngular(),
    provideRouter(routes, withPreloading(PreloadAllModules)),
  ],
});
EOF
        print_status "main.ts actualizado"
    else
        print_status "main.ts ya está configurado correctamente"
    fi
fi

# 6. Crear app.component.ts standalone
print_info "Verificando app.component.ts..."

cat > src/app/app.component.ts << 'EOF'
import { Component } from '@angular/core';
import { IonApp, IonRouterOutlet } from '@ionic/angular/standalone';

@Component({
  selector: 'app-root',
  templateUrl: 'app.component.html',
  standalone: true,
  imports: [IonApp, IonRouterOutlet],
})
export class AppComponent {
  constructor() {}
}
EOF

print_status "app.component.ts actualizado"

# 7. Verificar app.component.html
print_info "Verificando app.component.html..."

cat > src/app/app.component.html << 'EOF'
<ion-app>
  <ion-router-outlet></ion-router-outlet>
</ion-app>
EOF

print_status "app.component.html actualizado"

# 8. Limpiar archivos innecesarios que pueden causar conflictos
print_info "Limpiando archivos innecesarios..."

# Eliminar app.module.ts si existe (no se necesita con standalone)
if [[ -f "src/app/app.module.ts" ]]; then
    mv src/app/app.module.ts src/app/app.module.ts.backup
    print_status "app.module.ts respaldado (no necesario con standalone)"
fi

# Eliminar home.module.ts si existe
if [[ -f "src/app/home/home.module.ts" ]]; then
    mv src/app/home/home.module.ts src/app/home/home.module.ts.backup
    print_status "home.module.ts respaldado (no necesario con standalone)"
fi

# 9. Verificar package.json para dependencias
print_info "Verificando dependencias..."

if [[ -f "package.json" ]]; then
    if ! grep -q "@ionic/angular" package.json; then
        print_warning "Asegúrate de tener @ionic/angular instalado"
        print_info "Ejecuta: npm install @ionic/angular"
    fi
fi

# 10. Crear script de verificación final
print_info "Creando script de verificación..."

cat > verify-setup.sh << 'EOF'
#!/bin/zsh

echo "🔍 Verificando configuración..."

# Verificar archivos clave
files=(
    "src/app/models/todo.model.ts"
    "src/app/services/todo.service.ts"
    "src/app/home/home.page.ts"
    "src/app/components/create-list-modal/create-list-modal.component.ts"
    "src/app/components/task-detail-modal/task-detail-modal.component.ts"
    "src/app/app.routes.ts"
    "src/main.ts"
)

for file in $files; do
    if [[ -f "$file" ]]; then
        echo "✅ $file"
    else
        echo "❌ $file"
    fi
done

echo ""
echo "🚀 Para ejecutar la app:"
echo "ionic serve"
EOF

chmod +x verify-setup.sh

print_status "Script de verificación creado"

# Mostrar resumen final
echo ""
print_header "🎉 ¡Corrección completada!"
echo ""
print_info "Cambios realizados:"
echo "  ✅ Corregida sintaxis de templates (trackBy, filter)"
echo "  ✅ Agregados métodos faltantes en componentes"
echo "  ✅ Corregidas importaciones de IonicModule"
echo "  ✅ Configurado main.ts para standalone components"
echo "  ✅ Actualizado app.component.ts"
echo "  ✅ Corregidos bindings de fecha en task-detail-modal"
echo "  ✅ Eliminados archivos de módulos innecesarios"
echo ""
print_info "Próximos pasos:"
echo "  1. Ejecuta: ./verify-setup.sh (para verificar)"
echo "  2. Ejecuta: ionic serve"
echo "  3. Si hay errores, ejecuta: npm install"
echo ""
print_status "¡La aplicación debería funcionar correctamente ahora! 🚀"
