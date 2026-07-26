import { Request, Response } from 'express';
import jwt from 'jsonwebtoken';
import { BaseController } from './BaseController.js';
import { config } from '../config/unifiedConfig.js';

export class AuthController extends BaseController {
  async login(req: Request, res: Response): Promise<void> {
    try {
      const { username, password } = req.body;

      // Default admin credentials
      if (username === 'admin' && password === 'admin123') {
        const token = jwt.sign({ sub: 'admin', role: 'admin' }, config.jwtSecret, {
          expiresIn: '7d',
        });
        this.handleSuccess(res, { token, user: { username: 'admin', role: 'admin' } });
        return;
      }

      res.status(401).json({
        success: false,
        error: { message: 'Invalid admin credentials' },
      });
    } catch (error) {
      this.handleError(error, res, 'adminLogin');
    }
  }
}
