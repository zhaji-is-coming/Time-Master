export class DateUtils {
  static formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = `${date.getMonth() + 1}`.padStart(2, '0');
    const day = `${date.getDate()}`.padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  static parseDate(dateStr: string): Date {
    // 验证日期格式 YYYY-MM-DD
    const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
    if (!dateRegex.test(dateStr)) {
      // 格式无效，返回当前日期
      return new Date();
    }
    
    const parts = dateStr.split('-');
    const year = Number(parts[0]);
    const month = Number(parts[1]) - 1;
    const day = Number(parts[2]);
    
    const date = new Date(year, month, day);
    // 验证日期是否有效
    if (isNaN(date.getTime())) {
      return new Date();
    }
    
    return date;
  }

  static startOfDay(date: Date): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate());
  }

  static diffInDays(from: Date, to: Date): number {
    const fromMs = DateUtils.startOfDay(from).getTime();
    const toMs = DateUtils.startOfDay(to).getTime();
    const oneDayMs = 24 * 60 * 60 * 1000;
    return Math.round((toMs - fromMs) / oneDayMs);
  }

  static formatCountdown(daysRemaining: number): string {
    if (daysRemaining > 0) {
      return `还剩 ${daysRemaining} 天`;
    }
    if (daysRemaining === 0) {
      return '今天';
    }
    return `已过期 ${Math.abs(daysRemaining)} 天`;
  }

  static addDays(date: Date, days: number): Date {
    const result = new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }
}
