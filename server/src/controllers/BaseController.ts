import { Response } from 'express';
import * as Sentry from '@sentry/node';

export abstract class BaseController {
  protected handleSuccess<T>(res: Response, data: T, statusCode = 200): void {
    res.status(statusCode).json({
      success: true,
      data,
    });
  }

  protected handleError(error: unknown, res: Response, contextMessage: string): void {
    console.error(`[Controller Error - ${contextMessage}]:`, error);
    Sentry.captureException(error);

    const message = error instanceof Error ? error.message : 'Internal Server Error';
    res.status(500).json({
      success: false,
      error: {
        code: 'SERVER_ERROR',
        message: `${contextMessage}: ${message}`,
      },
    });
  }
}
