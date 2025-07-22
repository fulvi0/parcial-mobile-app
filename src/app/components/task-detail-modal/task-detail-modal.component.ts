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
  ) { }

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
      message: '¡Tarea creada exitosamente!',
      duration: 2000,
      color: 'success',
      position: 'top',
      icon: 'checkmark-circle'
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

  /**
   * Método para cancelar la creación de tarea
   * Incluye confirmación si hay datos ingresados
   */
  async cancelTask() {
    // Verificar si hay datos ingresados
    const hasData = this.newTask.title.trim() ||
      this.newTask.description.trim() ||
      this.newTask.dueDate ||
      this.newTask.priority !== 'medium' ||
      this.newTask.category !== 'personal';

    if (hasData) {
      // Mostrar confirmación si hay datos
      const alert = await this.alertCtrl.create({
        header: 'Cancelar Tarea',
        message: '¿Estás seguro de que quieres cancelar? Se perderán los datos ingresados.',
        buttons: [
          {
            text: 'Continuar Editando',
            role: 'cancel',
            cssClass: 'secondary'
          },
          {
            text: 'Sí, Cancelar',
            cssClass: 'danger',
            handler: () => {
              this.performCancel();
            }
          }
        ]
      });

      await alert.present();
    } else {
      // Si no hay datos, cancelar directamente
      this.performCancel();
    }
  }

  /**
   * Ejecuta la cancelación de la tarea
   */
  private async performCancel() {
    this.resetForm();
    this.showAddTaskForm = false;

    // Mostrar mensaje de cancelación
    const toast = await this.toastCtrl.create({
      message: 'Creación de tarea cancelada',
      duration: 1500,
      color: 'medium',
      position: 'bottom',
      icon: 'arrow-back'
    });
    await toast.present();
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