export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5"
  }
  graphql_public: {
    Tables: {
      [_ in never]: never
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      graphql: {
        Args: {
          extensions?: Json
          operationName?: string
          query?: string
          variables?: Json
        }
        Returns: Json
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
  public: {
    Tables: {
      appointments: {
        Row: {
          address: string | null
          created_at: string | null
          customer_id: string
          id: string
          job_id: string
          note: string | null
          offer_id: string
          provider_id: string
          scheduled_at: string
          status: string
          updated_at: string | null
        }
        Insert: {
          address?: string | null
          created_at?: string | null
          customer_id: string
          id?: string
          job_id: string
          note?: string | null
          offer_id: string
          provider_id: string
          scheduled_at: string
          status?: string
          updated_at?: string | null
        }
        Update: {
          address?: string | null
          created_at?: string | null
          customer_id?: string
          id?: string
          job_id?: string
          note?: string | null
          offer_id?: string
          provider_id?: string
          scheduled_at?: string
          status?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "appointments_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "appointments_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "appointments_offer_id_fkey"
            columns: ["offer_id"]
            isOneToOne: false
            referencedRelation: "offers"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "appointments_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      categories: {
        Row: {
          created_at: string | null
          icon: string | null
          id: string
          is_active: boolean | null
          name: string
          parent_id: string | null
          slug: string
          sort_order: number | null
        }
        Insert: {
          created_at?: string | null
          icon?: string | null
          id?: string
          is_active?: boolean | null
          name: string
          parent_id?: string | null
          slug: string
          sort_order?: number | null
        }
        Update: {
          created_at?: string | null
          icon?: string | null
          id?: string
          is_active?: boolean | null
          name?: string
          parent_id?: string | null
          slug?: string
          sort_order?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "categories_parent_id_fkey"
            columns: ["parent_id"]
            isOneToOne: false
            referencedRelation: "categories"
            referencedColumns: ["id"]
          },
        ]
      }
      cities: {
        Row: {
          created_at: string | null
          id: string
          is_active: boolean | null
          name: string
          plate_code: string | null
          slug: string
          sort_order: number | null
          updated_at: string | null
        }
        Insert: {
          created_at?: string | null
          id?: string
          is_active?: boolean | null
          name: string
          plate_code?: string | null
          slug: string
          sort_order?: number | null
          updated_at?: string | null
        }
        Update: {
          created_at?: string | null
          id?: string
          is_active?: boolean | null
          name?: string
          plate_code?: string | null
          slug?: string
          sort_order?: number | null
          updated_at?: string | null
        }
        Relationships: []
      }
      conversations: {
        Row: {
          created_at: string | null
          customer_id: string
          id: string
          job_id: string | null
          last_message_at: string | null
          last_message_text: string | null
          provider_id: string
        }
        Insert: {
          created_at?: string | null
          customer_id: string
          id?: string
          job_id?: string | null
          last_message_at?: string | null
          last_message_text?: string | null
          provider_id: string
        }
        Update: {
          created_at?: string | null
          customer_id?: string
          id?: string
          job_id?: string | null
          last_message_at?: string | null
          last_message_text?: string | null
          provider_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "conversations_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "conversations_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "conversations_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      corporate_profiles: {
        Row: {
          address: string | null
          authorized_person_name: string | null
          authorized_person_title: string | null
          city: string | null
          company_name: string
          created_at: string | null
          district: string | null
          id: string
          is_verified: boolean | null
          profile_id: string
          sector: string | null
          tax_number: string | null
          tax_office: string | null
          updated_at: string | null
        }
        Insert: {
          address?: string | null
          authorized_person_name?: string | null
          authorized_person_title?: string | null
          city?: string | null
          company_name: string
          created_at?: string | null
          district?: string | null
          id?: string
          is_verified?: boolean | null
          profile_id: string
          sector?: string | null
          tax_number?: string | null
          tax_office?: string | null
          updated_at?: string | null
        }
        Update: {
          address?: string | null
          authorized_person_name?: string | null
          authorized_person_title?: string | null
          city?: string | null
          company_name?: string
          created_at?: string | null
          district?: string | null
          id?: string
          is_verified?: boolean | null
          profile_id?: string
          sector?: string | null
          tax_number?: string | null
          tax_office?: string | null
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "corporate_profiles_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: true
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      districts: {
        Row: {
          city_id: string
          created_at: string | null
          id: string
          is_active: boolean | null
          name: string
          slug: string
          sort_order: number | null
          updated_at: string | null
        }
        Insert: {
          city_id: string
          created_at?: string | null
          id?: string
          is_active?: boolean | null
          name: string
          slug: string
          sort_order?: number | null
          updated_at?: string | null
        }
        Update: {
          city_id?: string
          created_at?: string | null
          id?: string
          is_active?: boolean | null
          name?: string
          slug?: string
          sort_order?: number | null
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "districts_city_id_fkey"
            columns: ["city_id"]
            isOneToOne: false
            referencedRelation: "cities"
            referencedColumns: ["id"]
          },
        ]
      }
      jobs: {
        Row: {
          address: string | null
          budget_max: number | null
          budget_min: number | null
          category_id: string
          city: string | null
          created_at: string | null
          customer_id: string
          description: string | null
          district: string | null
          id: string
          image_urls: string[] | null
          is_urgent: boolean | null
          latitude: number | null
          longitude: number | null
          preferred_date: string | null
          status: string
          title: string
          updated_at: string | null
        }
        Insert: {
          address?: string | null
          budget_max?: number | null
          budget_min?: number | null
          category_id: string
          city?: string | null
          created_at?: string | null
          customer_id: string
          description?: string | null
          district?: string | null
          id?: string
          image_urls?: string[] | null
          is_urgent?: boolean | null
          latitude?: number | null
          longitude?: number | null
          preferred_date?: string | null
          status?: string
          title: string
          updated_at?: string | null
        }
        Update: {
          address?: string | null
          budget_max?: number | null
          budget_min?: number | null
          category_id?: string
          city?: string | null
          created_at?: string | null
          customer_id?: string
          description?: string | null
          district?: string | null
          id?: string
          image_urls?: string[] | null
          is_urgent?: boolean | null
          latitude?: number | null
          longitude?: number | null
          preferred_date?: string | null
          status?: string
          title?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "jobs_category_id_fkey"
            columns: ["category_id"]
            isOneToOne: false
            referencedRelation: "categories"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "jobs_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      legal_consents: {
        Row: {
          accepted: boolean
          accepted_at: string | null
          consent_type: string
          created_at: string | null
          document_version: string
          id: string
          updated_at: string | null
          user_id: string
        }
        Insert: {
          accepted?: boolean
          accepted_at?: string | null
          consent_type: string
          created_at?: string | null
          document_version?: string
          id?: string
          updated_at?: string | null
          user_id: string
        }
        Update: {
          accepted?: boolean
          accepted_at?: string | null
          consent_type?: string
          created_at?: string | null
          document_version?: string
          id?: string
          updated_at?: string | null
          user_id?: string
        }
        Relationships: []
      }
      media_files: {
        Row: {
          created_at: string | null
          duration_seconds: number | null
          entity_id: string
          entity_type: string
          height: number | null
          id: string
          mime_type: string
          object_key: string
          owner_id: string
          size_bytes: number
          url: string
          width: number | null
        }
        Insert: {
          created_at?: string | null
          duration_seconds?: number | null
          entity_id: string
          entity_type: string
          height?: number | null
          id?: string
          mime_type: string
          object_key: string
          owner_id: string
          size_bytes: number
          url: string
          width?: number | null
        }
        Update: {
          created_at?: string | null
          duration_seconds?: number | null
          entity_id?: string
          entity_type?: string
          height?: number | null
          id?: string
          mime_type?: string
          object_key?: string
          owner_id?: string
          size_bytes?: number
          url?: string
          width?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "media_files_owner_id_fkey"
            columns: ["owner_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      messages: {
        Row: {
          conversation_id: string
          created_at: string | null
          id: string
          image_url: string | null
          is_read: boolean | null
          sender_id: string
          text: string | null
        }
        Insert: {
          conversation_id: string
          created_at?: string | null
          id?: string
          image_url?: string | null
          is_read?: boolean | null
          sender_id: string
          text?: string | null
        }
        Update: {
          conversation_id?: string
          created_at?: string | null
          id?: string
          image_url?: string | null
          is_read?: boolean | null
          sender_id?: string
          text?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "messages_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "messages_sender_id_fkey"
            columns: ["sender_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      notification_tokens: {
        Row: {
          created_at: string | null
          fcm_token: string
          id: string
          platform: string
          profile_id: string
        }
        Insert: {
          created_at?: string | null
          fcm_token: string
          id?: string
          platform: string
          profile_id: string
        }
        Update: {
          created_at?: string | null
          fcm_token?: string
          id?: string
          platform?: string
          profile_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "notification_tokens_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      notifications: {
        Row: {
          body: string
          created_at: string | null
          data: Json | null
          id: string
          is_read: boolean | null
          profile_id: string
          title: string
        }
        Insert: {
          body: string
          created_at?: string | null
          data?: Json | null
          id?: string
          is_read?: boolean | null
          profile_id: string
          title: string
        }
        Update: {
          body?: string
          created_at?: string | null
          data?: Json | null
          id?: string
          is_read?: boolean | null
          profile_id?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "notifications_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      offers: {
        Row: {
          created_at: string | null
          description: string | null
          estimated_duration: string | null
          id: string
          job_id: string
          price: number
          provider_id: string
          status: string
          updated_at: string | null
        }
        Insert: {
          created_at?: string | null
          description?: string | null
          estimated_duration?: string | null
          id?: string
          job_id: string
          price: number
          provider_id: string
          status?: string
          updated_at?: string | null
        }
        Update: {
          created_at?: string | null
          description?: string | null
          estimated_duration?: string | null
          id?: string
          job_id?: string
          price?: number
          provider_id?: string
          status?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "offers_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "offers_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      payout_requests: {
        Row: {
          amount: number
          completed_at: string | null
          created_at: string | null
          iban: string
          id: string
          iyzico_payout_id: string | null
          provider_id: string
          status: string | null
          transaction_id: string
        }
        Insert: {
          amount: number
          completed_at?: string | null
          created_at?: string | null
          iban: string
          id?: string
          iyzico_payout_id?: string | null
          provider_id: string
          status?: string | null
          transaction_id: string
        }
        Update: {
          amount?: number
          completed_at?: string | null
          created_at?: string | null
          iban?: string
          id?: string
          iyzico_payout_id?: string | null
          provider_id?: string
          status?: string | null
          transaction_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "payout_requests_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "payout_requests_transaction_id_fkey"
            columns: ["transaction_id"]
            isOneToOne: false
            referencedRelation: "transactions"
            referencedColumns: ["id"]
          },
        ]
      }
      portfolio_items: {
        Row: {
          created_at: string | null
          description: string | null
          id: string
          image_url: string
          provider_id: string
          sort_order: number | null
          title: string | null
        }
        Insert: {
          created_at?: string | null
          description?: string | null
          id?: string
          image_url: string
          provider_id: string
          sort_order?: number | null
          title?: string | null
        }
        Update: {
          created_at?: string | null
          description?: string | null
          id?: string
          image_url?: string
          provider_id?: string
          sort_order?: number | null
          title?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "portfolio_items_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      profiles: {
        Row: {
          address: string | null
          avatar_url: string | null
          city: string | null
          created_at: string | null
          customer_type: string | null
          district: string | null
          email: string | null
          full_name: string
          id: string
          is_active: boolean | null
          is_profile_completed: boolean | null
          latitude: number | null
          longitude: number | null
          phone: string
          preferred_category_ids: string[] | null
          role: string
          updated_at: string | null
        }
        Insert: {
          address?: string | null
          avatar_url?: string | null
          city?: string | null
          created_at?: string | null
          customer_type?: string | null
          district?: string | null
          email?: string | null
          full_name: string
          id: string
          is_active?: boolean | null
          is_profile_completed?: boolean | null
          latitude?: number | null
          longitude?: number | null
          phone: string
          preferred_category_ids?: string[] | null
          role?: string
          updated_at?: string | null
        }
        Update: {
          address?: string | null
          avatar_url?: string | null
          city?: string | null
          created_at?: string | null
          customer_type?: string | null
          district?: string | null
          email?: string | null
          full_name?: string
          id?: string
          is_active?: boolean | null
          is_profile_completed?: boolean | null
          latitude?: number | null
          longitude?: number | null
          phone?: string
          preferred_category_ids?: string[] | null
          role?: string
          updated_at?: string | null
        }
        Relationships: []
      }
      provider_document_types: {
        Row: {
          code: string
          created_at: string | null
          description: string | null
          icon: string | null
          id: string
          is_active: boolean | null
          is_required: boolean | null
          sort_order: number | null
          title: string
          updated_at: string | null
        }
        Insert: {
          code: string
          created_at?: string | null
          description?: string | null
          icon?: string | null
          id?: string
          is_active?: boolean | null
          is_required?: boolean | null
          sort_order?: number | null
          title: string
          updated_at?: string | null
        }
        Update: {
          code?: string
          created_at?: string | null
          description?: string | null
          icon?: string | null
          id?: string
          is_active?: boolean | null
          is_required?: boolean | null
          sort_order?: number | null
          title?: string
          updated_at?: string | null
        }
        Relationships: []
      }
      provider_documents: {
        Row: {
          admin_note: string | null
          created_at: string | null
          document_type: string | null
          document_type_id: string | null
          file_url: string
          id: string
          provider_id: string
          reviewed_at: string | null
          reviewed_by: string | null
          status: string
          updated_at: string | null
        }
        Insert: {
          admin_note?: string | null
          created_at?: string | null
          document_type?: string | null
          document_type_id?: string | null
          file_url: string
          id?: string
          provider_id: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: string
          updated_at?: string | null
        }
        Update: {
          admin_note?: string | null
          created_at?: string | null
          document_type?: string | null
          document_type_id?: string | null
          file_url?: string
          id?: string
          provider_id?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "provider_documents_document_type_id_fkey"
            columns: ["document_type_id"]
            isOneToOne: false
            referencedRelation: "provider_document_types"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "provider_documents_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "provider_documents_reviewed_by_fkey"
            columns: ["reviewed_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      provider_payment_details: {
        Row: {
          account_holder_name: string | null
          created_at: string | null
          iban: string | null
          id: string
          identity_number: string | null
          profile_id: string
          provider_profile_id: string | null
          tax_number: string | null
          updated_at: string | null
        }
        Insert: {
          account_holder_name?: string | null
          created_at?: string | null
          iban?: string | null
          id?: string
          identity_number?: string | null
          profile_id: string
          provider_profile_id?: string | null
          tax_number?: string | null
          updated_at?: string | null
        }
        Update: {
          account_holder_name?: string | null
          created_at?: string | null
          iban?: string | null
          id?: string
          identity_number?: string | null
          profile_id?: string
          provider_profile_id?: string | null
          tax_number?: string | null
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "provider_payment_details_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: true
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "provider_payment_details_provider_profile_id_fkey"
            columns: ["provider_profile_id"]
            isOneToOne: true
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      provider_profiles: {
        Row: {
          avg_rating: number | null
          category_id: string
          created_at: string | null
          description: string | null
          emergency_radius_km: number | null
          emergency_service: boolean | null
          experience_years: number | null
          id: string
          is_available: boolean | null
          is_verified: boolean | null
          profile_id: string
          title: string
          total_jobs: number | null
          total_reviews: number | null
          updated_at: string | null
          verification_note: string | null
          verification_status: string
          verified_at: string | null
          verified_by: string | null
          working_districts: string[] | null
        }
        Insert: {
          avg_rating?: number | null
          category_id: string
          created_at?: string | null
          description?: string | null
          emergency_radius_km?: number | null
          emergency_service?: boolean | null
          experience_years?: number | null
          id?: string
          is_available?: boolean | null
          is_verified?: boolean | null
          profile_id: string
          title: string
          total_jobs?: number | null
          total_reviews?: number | null
          updated_at?: string | null
          verification_note?: string | null
          verification_status?: string
          verified_at?: string | null
          verified_by?: string | null
          working_districts?: string[] | null
        }
        Update: {
          avg_rating?: number | null
          category_id?: string
          created_at?: string | null
          description?: string | null
          emergency_radius_km?: number | null
          emergency_service?: boolean | null
          experience_years?: number | null
          id?: string
          is_available?: boolean | null
          is_verified?: boolean | null
          profile_id?: string
          title?: string
          total_jobs?: number | null
          total_reviews?: number | null
          updated_at?: string | null
          verification_note?: string | null
          verification_status?: string
          verified_at?: string | null
          verified_by?: string | null
          working_districts?: string[] | null
        }
        Relationships: [
          {
            foreignKeyName: "provider_profiles_category_id_fkey"
            columns: ["category_id"]
            isOneToOne: false
            referencedRelation: "categories"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "provider_profiles_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: true
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "provider_profiles_verified_by_fkey"
            columns: ["verified_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      provider_sub_merchants: {
        Row: {
          address: string | null
          city: string | null
          created_at: string | null
          district: string | null
          email: string
          gsm_number: string
          iban: string
          id: string
          identity_number: string | null
          legal_company_title: string | null
          name: string
          provider_id: string
          sub_merchant_key: string
          sub_merchant_status: string | null
          tax_number: string | null
          tax_office: string | null
          updated_at: string | null
        }
        Insert: {
          address?: string | null
          city?: string | null
          created_at?: string | null
          district?: string | null
          email: string
          gsm_number: string
          iban: string
          id?: string
          identity_number?: string | null
          legal_company_title?: string | null
          name: string
          provider_id: string
          sub_merchant_key: string
          sub_merchant_status?: string | null
          tax_number?: string | null
          tax_office?: string | null
          updated_at?: string | null
        }
        Update: {
          address?: string | null
          city?: string | null
          created_at?: string | null
          district?: string | null
          email?: string
          gsm_number?: string
          iban?: string
          id?: string
          identity_number?: string | null
          legal_company_title?: string | null
          name?: string
          provider_id?: string
          sub_merchant_key?: string
          sub_merchant_status?: string | null
          tax_number?: string | null
          tax_office?: string | null
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "provider_sub_merchants_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: true
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      refund_requests: {
        Row: {
          admin_note: string | null
          amount: number
          created_at: string | null
          id: string
          iyzico_refund_id: string | null
          job_id: string
          processed_at: string | null
          reason: string
          requested_by: string
          status: string | null
          transaction_id: string
        }
        Insert: {
          admin_note?: string | null
          amount: number
          created_at?: string | null
          id?: string
          iyzico_refund_id?: string | null
          job_id: string
          processed_at?: string | null
          reason: string
          requested_by: string
          status?: string | null
          transaction_id: string
        }
        Update: {
          admin_note?: string | null
          amount?: number
          created_at?: string | null
          id?: string
          iyzico_refund_id?: string | null
          job_id?: string
          processed_at?: string | null
          reason?: string
          requested_by?: string
          status?: string | null
          transaction_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "refund_requests_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "refund_requests_requested_by_fkey"
            columns: ["requested_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "refund_requests_transaction_id_fkey"
            columns: ["transaction_id"]
            isOneToOne: false
            referencedRelation: "transactions"
            referencedColumns: ["id"]
          },
        ]
      }
      reviews: {
        Row: {
          comment: string | null
          created_at: string | null
          id: string
          job_id: string
          provider_id: string
          rating: number
          reviewer_id: string
        }
        Insert: {
          comment?: string | null
          created_at?: string | null
          id?: string
          job_id: string
          provider_id: string
          rating: number
          reviewer_id: string
        }
        Update: {
          comment?: string | null
          created_at?: string | null
          id?: string
          job_id?: string
          provider_id?: string
          rating?: number
          reviewer_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "reviews_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "reviews_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "reviews_reviewer_id_fkey"
            columns: ["reviewer_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      service_regions: {
        Row: {
          city_id: string
          created_at: string | null
          district_id: string | null
          id: string
          is_active: boolean | null
          sort_order: number | null
          updated_at: string | null
        }
        Insert: {
          city_id: string
          created_at?: string | null
          district_id?: string | null
          id?: string
          is_active?: boolean | null
          sort_order?: number | null
          updated_at?: string | null
        }
        Update: {
          city_id?: string
          created_at?: string | null
          district_id?: string | null
          id?: string
          is_active?: boolean | null
          sort_order?: number | null
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "service_regions_city_id_fkey"
            columns: ["city_id"]
            isOneToOne: false
            referencedRelation: "cities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "service_regions_district_id_fkey"
            columns: ["district_id"]
            isOneToOne: false
            referencedRelation: "districts"
            referencedColumns: ["id"]
          },
        ]
      }
      transactions: {
        Row: {
          amount: number
          commission_amount: number | null
          commission_rate: number | null
          created_at: string | null
          customer_id: string
          id: string
          job_id: string
          offer_id: string
          paid_at: string | null
          payment_id: string | null
          payment_status: string
          payment_transaction_id: string | null
          provider_amount: number | null
          provider_id: string
          refunded_at: string | null
          sub_merchant_key: string | null
          sub_merchant_payout_amount: number | null
          sub_merchant_payout_rate: number | null
          sub_merchant_price: number | null
          transferred_at: string | null
          updated_at: string | null
        }
        Insert: {
          amount: number
          commission_amount?: number | null
          commission_rate?: number | null
          created_at?: string | null
          customer_id: string
          id?: string
          job_id: string
          offer_id: string
          paid_at?: string | null
          payment_id?: string | null
          payment_status?: string
          payment_transaction_id?: string | null
          provider_amount?: number | null
          provider_id: string
          refunded_at?: string | null
          sub_merchant_key?: string | null
          sub_merchant_payout_amount?: number | null
          sub_merchant_payout_rate?: number | null
          sub_merchant_price?: number | null
          transferred_at?: string | null
          updated_at?: string | null
        }
        Update: {
          amount?: number
          commission_amount?: number | null
          commission_rate?: number | null
          created_at?: string | null
          customer_id?: string
          id?: string
          job_id?: string
          offer_id?: string
          paid_at?: string | null
          payment_id?: string | null
          payment_status?: string
          payment_transaction_id?: string | null
          provider_amount?: number | null
          provider_id?: string
          refunded_at?: string | null
          sub_merchant_key?: string | null
          sub_merchant_payout_amount?: number | null
          sub_merchant_payout_rate?: number | null
          sub_merchant_price?: number | null
          transferred_at?: string | null
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "transactions_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "transactions_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "transactions_offer_id_fkey"
            columns: ["offer_id"]
            isOneToOne: false
            referencedRelation: "offers"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "transactions_provider_id_fkey"
            columns: ["provider_id"]
            isOneToOne: false
            referencedRelation: "provider_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      accept_offer: {
        Args: { p_offer_id: string }
        Returns: {
          created_at: string | null
          description: string | null
          estimated_duration: string | null
          id: string
          job_id: string
          price: number
          provider_id: string
          status: string
          updated_at: string | null
        }
        SetofOptions: {
          from: "*"
          to: "offers"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      can_read_business_profile: {
        Args: { p_profile_id: string }
        Returns: boolean
      }
      can_read_job_from_own_offer: {
        Args: { p_job_id: string }
        Returns: boolean
      }
      check_phone_exists: { Args: { phone_number: string }; Returns: boolean }
      create_appointment_for_offer: {
        Args: {
          p_address?: string
          p_note?: string
          p_offer_id: string
          p_scheduled_at: string
        }
        Returns: {
          address: string | null
          created_at: string | null
          customer_id: string
          id: string
          job_id: string
          note: string | null
          offer_id: string
          provider_id: string
          scheduled_at: string
          status: string
          updated_at: string | null
        }
        SetofOptions: {
          from: "*"
          to: "appointments"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      create_offer: {
        Args: {
          p_description?: string
          p_estimated_duration?: string
          p_job_id: string
          p_price: number
          p_provider_id: string
        }
        Returns: {
          created_at: string | null
          description: string | null
          estimated_duration: string | null
          id: string
          job_id: string
          price: number
          provider_id: string
          status: string
          updated_at: string | null
        }
        SetofOptions: {
          from: "*"
          to: "offers"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      get_customer_job_stats: { Args: { customer_id: string }; Returns: Json }
      get_or_create_conversation_for_job: {
        Args: { p_job_id: string; p_provider_id: string }
        Returns: {
          created_at: string | null
          customer_id: string
          id: string
          job_id: string | null
          last_message_at: string | null
          last_message_text: string | null
          provider_id: string
        }
        SetofOptions: {
          from: "*"
          to: "conversations"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      is_admin: { Args: never; Returns: boolean }
      update_appointment_status: {
        Args: { p_appointment_id: string; p_status: string }
        Returns: {
          address: string | null
          created_at: string | null
          customer_id: string
          id: string
          job_id: string
          note: string | null
          offer_id: string
          provider_id: string
          scheduled_at: string
          status: string
          updated_at: string | null
        }
        SetofOptions: {
          from: "*"
          to: "appointments"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      get_admin_dashboard_aggregates: {
        Args: never
        Returns: Json
      }
      get_admin_recent_activity: {
        Args: { p_limit?: number }
        Returns: {
          activity_type: string
          created_at: string
          detail: string
          id: string
          title: string
        }[]
      }
      get_provider_document_stats: {
        Args: { p_provider_ids: string[] }
        Returns: {
          approved_count: number
          completion_rate: number
          missing_documents: number
          provider_id: string
        }[]
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  graphql_public: {
    Enums: {},
  },
  public: {
    Enums: {},
  },
} as const
