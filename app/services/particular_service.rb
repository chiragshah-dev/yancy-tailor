class ParticularService

    def self.set_particular(params)
      Particular.find(params[:id])
    end
   
    def self.all_particular
      @particulars = Particular.paginate( page: params[:page])
    end
  
    def self.create(params)
      params[:measurement] = params[:measurement].reject(&:empty?)
      @particular = Particular.new(params)
      if @particular.save
        true
      else
        false
      end
    end
  
    def self.update(params, particular)
      params[:measurement] = params[:measurement].reject(&:empty?)
      if @particular = particular.update(params)
        true
      else
        false
      end
    end
  
    def self.destroy(particular)
      begin
        if @particular = particular.destroy
          true
        else
          false
        end
      rescue ActiveRecord::InvalidForeignKey => e
        Rails.logger.error "Foreign key violation error: #{e.message}"
        false
      end
    end
  
  end