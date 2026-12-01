import { z } from 'zod';

export const loginSchema = z.object({
  email: z.string().email('Correo electrónico inválido'),
  password: z.string().min(6, 'La contraseña debe tener al menos 6 caracteres'),
});

export const registerSchema = z.object({
  fullName: z.string().min(3, 'El nombre completo debe tener al menos 3 caracteres').max(80),
  email: z.string().email('Correo electrónico inválido'),
  password: z
    .string()
    .min(8, 'La contraseña debe tener al menos 8 caracteres')
    .regex(/[A-Z]/, 'Debe incluir al menos una mayúscula')
    .regex(/[0-9]/, 'Debe incluir al menos un número'),
});

export const refreshSchema = z.object({
  refreshToken: z.string().min(10, 'Refresh token requerido'),
});

export const logoutSchema = z.object({
  refreshToken: z.string().optional(),
});

export const verifyPinSchema = z.object({
  pin: z.string().regex(/^\d{4}$/, 'El PIN debe ser de 4 dígitos'),
});
