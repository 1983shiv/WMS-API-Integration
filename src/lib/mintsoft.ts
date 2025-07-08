export interface MintsoftApiCredentials {
  apiKey: string;
  baseUrl?: string;
}

export interface MintsoftOrder {
  id: string;
  orderNumber: string;
  customerName: string;
  status: string;
  createdDate: string;
  totalAmount: number;
  // Add more fields as needed based on Mintsoft API response
}

export interface MintsoftApiResponse<T> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}

export class MintsoftApiClient {
  private apiKey: string;
  private baseUrl: string;

  constructor(credentials: MintsoftApiCredentials) {
    this.apiKey = credentials.apiKey;
    this.baseUrl = credentials.baseUrl || 'https://api.mintsoft.co.uk/api';
  }

  private async makeRequest<T>(
    endpoint: string,
    options: RequestInit = {}
  ): Promise<MintsoftApiResponse<T>> {
    try {
      const url = `${this.baseUrl}${endpoint}`;
      
      const response = await fetch(url, {
        ...options,
        headers: {
          'Authorization': `Bearer ${this.apiKey}`,
          'Content-Type': 'application/json',
          ...options.headers,
        },
      });

      if (!response.ok) {
        return {
          success: false,
          error: `HTTP ${response.status}: ${response.statusText}`,
        };
      }

      const data = await response.json();
      
      return {
        success: true,
        data,
      };
    } catch (error) {
      return {
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error occurred',
      };
    }
  }

  async searchOrders(params: {
    page?: number;
    limit?: number;
    status?: string;
    dateFrom?: string;
    dateTo?: string;
    customerName?: string;
  } = {}): Promise<MintsoftApiResponse<MintsoftOrder[]>> {
    const searchParams = new URLSearchParams();
    
    if (params.page) searchParams.append('page', params.page.toString());
    if (params.limit) searchParams.append('limit', params.limit.toString());
    if (params.status) searchParams.append('status', params.status);
    if (params.dateFrom) searchParams.append('dateFrom', params.dateFrom);
    if (params.dateTo) searchParams.append('dateTo', params.dateTo);
    if (params.customerName) searchParams.append('customerName', params.customerName);

    const endpoint = `/orders?${searchParams.toString()}`;
    return this.makeRequest<MintsoftOrder[]>(endpoint);
  }

  async getOrder(orderId: string): Promise<MintsoftApiResponse<MintsoftOrder>> {
    return this.makeRequest<MintsoftOrder>(`/orders/${orderId}`);
  }

  async getOrdersByOrderNumber(orderNumber: string): Promise<MintsoftApiResponse<MintsoftOrder[]>> {
    return this.makeRequest<MintsoftOrder[]>(`/orders/search?orderNumber=${orderNumber}`);
  }

  // Add more methods as needed for other Mintsoft API endpoints
  async getInventory(): Promise<MintsoftApiResponse<Record<string, unknown>>> {
    return this.makeRequest<Record<string, unknown>>('/inventory');
  }

  async getCustomers(): Promise<MintsoftApiResponse<Record<string, unknown>>> {
    return this.makeRequest<Record<string, unknown>>('/customers');
  }
}
