# Tasks

## Persistence-generated technical fields
- [ ] `id` - генерувати на рівні persistence (`@Id` + UUID генерація через JPA або `DEFAULT` у БД).
- [ ] `createdAt` - автоматично при створенні (`@CreationTimestamp` або `DEFAULT CURRENT_TIMESTAMP` у БД).
- [ ] `updatedAt` - автоматично при оновленні (`@UpdateTimestamp` або `@PreUpdate`; якщо чисто в БД - через trigger).
- [ ] Переконатися, що `updated_at` реально змінюється на кожному `UPDATE` (через JPA timestamp-механізм або DB trigger).
