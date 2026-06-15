import { z } from 'zod';

export const BRANCHES = ['CSE', 'ISE', 'ECE', 'MECH', 'CIVIL', 'EEE', 'OTHER'] as const;
export const YEARS = ['1', '2', '3', '4'] as const;

const opportunityBase = z.object({
  title: z.string().trim().min(3).max(160),
  description: z.string().trim().min(1).max(5000),
  organizer: z.string().trim().min(1).max(160),
  applyLink: z.string().url().max(2000).optional(),
  deadline: z.string().datetime().optional(),
  branchTags: z.array(z.enum(BRANCHES)).max(7).default([]),
  yearTags: z.array(z.enum(YEARS)).max(4).default([]),
});

const documentBase = z.object({
  title: z.string().trim().min(3).max(160),
  subject: z.string().trim().min(1).max(120),
  branch: z.enum(BRANCHES),
  year: z.enum(YEARS),
  fileUrl: z.string().url().max(2000),
  fileSize: z.number().int().nonnegative().max(25 * 1024 * 1024),
});

export const experienceSchema = z.object({
  authorName: z.string().trim().min(1).max(160),
  company: z.string().trim().min(1).max(160),
  role: z.string().trim().min(1).max(160),
  content: z.string().trim().min(1).max(10000),
  year: z.enum(YEARS).optional(),
});

/** Discriminated payload: collection + its validated data. */
export const createContentSchema = z.discriminatedUnion('collection', [
  z.object({ collection: z.literal('internships'), data: opportunityBase }),
  z.object({ collection: z.literal('hackathons'), data: opportunityBase }),
  z.object({ collection: z.literal('certifications'), data: opportunityBase }),
  z.object({ collection: z.literal('notes'), data: documentBase }),
  z.object({ collection: z.literal('pyqs'), data: documentBase.extend({ examType: z.string().trim().max(80).optional() }) }),
  z.object({ collection: z.literal('experiences'), data: experienceSchema }),
]);

export type CreateContentInput = z.infer<typeof createContentSchema>;
